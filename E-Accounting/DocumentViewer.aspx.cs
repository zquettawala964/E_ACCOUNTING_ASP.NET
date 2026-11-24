using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Xml.Linq;

namespace E_Accounting
{
    public partial class DocumentViewer : Page
    {
        public long DocumentId { get; set; }
        public string DocumentTitle { get; set; }
        public string DocumentFormatLabel { get; set; }
        public string DocumentExtension { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            string idStr = Request.QueryString["id"];
            string action = (Request.QueryString["action"] ?? "view").ToLowerInvariant();

            if (!long.TryParse(idStr, out long docId) || docId <= 0)
            {
                ShowError("Invalid document identifier requested.");
                return;
            }

            try
            {
                string sql = @"
                    SELECT document_title, original_file_name, stored_file_path, mime_type
                    FROM dbo.documents
                    WHERE document_id = @id";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@id", docId));

                if (dt == null || dt.Rows.Count == 0)
                {
                    ShowError("The requested document was not found in the database.");
                    return;
                }

                string origName = dt.Rows[0]["original_file_name"].ToString();
                string docTitle = dt.Rows[0]["document_title"].ToString();
                string storedPath = dt.Rows[0]["stored_file_path"].ToString();
                string dbMime = dt.Rows[0]["mime_type"] != DBNull.Value ? dt.Rows[0]["mime_type"].ToString() : null;

                string physicalPath = Server.MapPath(storedPath);
                if (!File.Exists(physicalPath))
                {
                    ShowError("Document file not found on the server at " + Server.HtmlEncode(storedPath));
                    return;
                }

                string ext = Path.GetExtension(physicalPath).ToLowerInvariant();
                string downloadFileName = !string.IsNullOrEmpty(origName)
                    ? origName
                    : (!string.IsNullOrEmpty(docTitle) ? docTitle + ext : Path.GetFileName(physicalPath));

                // 1. ACTION: DOWNLOAD (Always download original document in its original format)
                if (action == "download")
                {
                    Response.Clear();
                    Response.ClearHeaders();
                    Response.Buffer = true;
                    Response.ContentType = "application/octet-stream";
                    Response.AddHeader("Content-Disposition", "attachment; filename=\"" + HttpUtility.UrlPathEncode(downloadFileName) + "\"");
                    Response.TransmitFile(physicalPath);
                    Response.Flush();
                    Response.End();
                    return;
                }

                // 2. ACTION: RAW (For client-side arrayBuffer preview if requested)
                if (action == "raw")
                {
                    Response.Clear();
                    Response.ClearHeaders();
                    Response.Buffer = true;
                    Response.ContentType = "application/octet-stream";
                    Response.TransmitFile(physicalPath);
                    Response.Flush();
                    Response.End();
                    return;
                }

                // 3. ACTION: VIEW
                DocumentId = docId;
                DocumentTitle = !string.IsNullOrEmpty(origName) ? origName : docTitle;
                DocumentExtension = ext;

                // PDF FILES: Open directly in browser tab with native PDF viewer
                if (ext == ".pdf")
                {
                    Response.Clear();
                    Response.ClearHeaders();
                    Response.Buffer = true;
                    Response.ContentType = "application/pdf";
                    Response.AddHeader("Content-Disposition", "inline; filename=\"" + HttpUtility.UrlPathEncode(downloadFileName) + "\"");
                    Response.TransmitFile(physicalPath);
                    Response.Flush();
                    Response.End();
                    return;
                }

                // IMAGE FORMATS: Open directly in browser tab
                if (IsImageExtension(ext))
                {
                    Response.Clear();
                    Response.ClearHeaders();
                    Response.Buffer = true;
                    Response.ContentType = ResolveImageContentType(ext);
                    Response.AddHeader("Content-Disposition", "inline; filename=\"" + HttpUtility.UrlPathEncode(downloadFileName) + "\"");
                    Response.TransmitFile(physicalPath);
                    Response.Flush();
                    Response.End();
                    return;
                }

                // TEXT / CSV FORMATS: Open directly in browser tab
                if (ext == ".txt" || ext == ".csv")
                {
                    Response.Clear();
                    Response.ClearHeaders();
                    Response.Buffer = true;
                    Response.ContentType = "text/plain; charset=utf-8";
                    Response.AddHeader("Content-Disposition", "inline; filename=\"" + HttpUtility.UrlPathEncode(downloadFileName) + "\"");
                    Response.TransmitFile(physicalPath);
                    Response.Flush();
                    Response.End();
                    return;
                }

                // WORD DOCUMENTS (.DOCX and .DOC):
                // Do NOT send binary download headers! Render in-browser preview tab!
                if (ext == ".docx")
                {
                    DocumentFormatLabel = "Microsoft Word Document (.docx)";
                    litDocContent.Text = ConvertDocxToHtml(physicalPath);
                    pnlWordViewer.Visible = true;
                    pnlError.Visible = false;
                    return;
                }

                if (ext == ".doc")
                {
                    DocumentFormatLabel = "Microsoft Word Document (.doc)";
                    litDocContent.Text = ConvertDocToHtml(physicalPath);
                    pnlWordViewer.Visible = true;
                    pnlError.Visible = false;
                    return;
                }

                // FALLBACK FOR OTHER FORMATS (e.g. text/html preview or structured preview)
                DocumentFormatLabel = ext.ToUpperInvariant().TrimStart('.') + " Document";
                litDocContent.Text = "<p><em>Document preview loaded for " + HttpUtility.HtmlEncode(downloadFileName) + ". Use the Download button above to save the original file.</em></p>";
                pnlWordViewer.Visible = true;
                pnlError.Visible = false;
            }
            catch (System.Threading.ThreadAbortException)
            {
                // Expected when Response.End() stops execution
            }
            catch (Exception ex)
            {
                ShowError("Error loading document: " + ex.Message);
            }
        }

        private void ShowError(string message)
        {
            lblError.Text = message;
            pnlError.Visible = true;
            pnlWordViewer.Visible = false;
        }

        private bool IsImageExtension(string ext)
        {
            return ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".gif" || ext == ".bmp" || ext == ".webp" || ext == ".svg";
        }

        private string ResolveImageContentType(string ext)
        {
            switch (ext)
            {
                case ".png": return "image/png";
                case ".jpg":
                case ".jpeg": return "image/jpeg";
                case ".gif": return "image/gif";
                case ".bmp": return "image/bmp";
                case ".webp": return "image/webp";
                case ".svg": return "image/svg+xml";
                default: return "image/jpeg";
            }
        }

        /// <summary>
        /// Converts a .docx document into clean, formatted HTML preserving paragraphs,
        /// headings, text styling (bold, italic, color), tables, lists, and embedded images.
        /// </summary>
        private string ConvertDocxToHtml(string filePath)
        {
            StringBuilder sb = new StringBuilder();
            try
            {
                using (FileStream fs = File.OpenRead(filePath))
                using (ZipArchive zip = new ZipArchive(fs, ZipArchiveMode.Read))
                {
                    // Map embedded image relationships
                    Dictionary<string, string> imageMap = new Dictionary<string, string>();
                    ZipArchiveEntry relsEntry = zip.GetEntry("word/_rels/document.xml.rels");
                    if (relsEntry != null)
                    {
                        using (Stream rStream = relsEntry.Open())
                        {
                            XDocument rDoc = XDocument.Load(rStream);
                            XNamespace relNs = "http://schemas.openxmlformats.org/package/2006/relationships";
                            foreach (XElement rel in rDoc.Descendants(relNs + "Relationship"))
                            {
                                string id = rel.Attribute("Id")?.Value;
                                string type = rel.Attribute("Type")?.Value;
                                string target = rel.Attribute("Target")?.Value;
                                if (!string.IsNullOrEmpty(id) && !string.IsNullOrEmpty(target) && type != null && type.Contains("/image"))
                                {
                                    string zipPath = target.StartsWith("/") ? target.TrimStart('/') : "word/" + target;
                                    ZipArchiveEntry imgEntry = zip.GetEntry(zipPath);
                                    if (imgEntry != null)
                                    {
                                        using (MemoryStream ms = new MemoryStream())
                                        {
                                            using (Stream isStream = imgEntry.Open())
                                            {
                                                isStream.CopyTo(ms);
                                            }
                                            string imgExt = Path.GetExtension(zipPath).ToLowerInvariant().TrimStart('.');
                                            string base64 = Convert.ToBase64String(ms.ToArray());
                                            imageMap[id] = "data:image/" + (imgExt == "jpg" ? "jpeg" : imgExt) + ";base64," + base64;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Parse document.xml
                    ZipArchiveEntry docEntry = zip.GetEntry("word/document.xml");
                    if (docEntry != null)
                    {
                        using (Stream dStream = docEntry.Open())
                        {
                            XDocument xdoc = XDocument.Load(dStream);
                            XNamespace w = "http://schemas.openxmlformats.org/wordprocessingml/2006/main";
                            XNamespace a = "http://schemas.openxmlformats.org/drawingml/2006/main";
                            XNamespace r = "http://schemas.openxmlformats.org/officeDocument/2006/relationships";

                            XElement body = xdoc.Descendants(w + "body").FirstOrDefault();
                            if (body != null)
                            {
                                foreach (XElement child in body.Elements())
                                {
                                    if (child.Name == w + "p")
                                    {
                                        RenderParagraph(child, sb, w, a, r, imageMap);
                                    }
                                    else if (child.Name == w + "tbl")
                                    {
                                        RenderTable(child, sb, w, a, r, imageMap);
                                    }
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                sb.Append("<div style='color:#b91c1c; padding:12px;'>Note: Displaying text extraction. ").Append(HttpUtility.HtmlEncode(ex.Message)).Append("</div>");
            }

            if (sb.Length == 0)
            {
                sb.Append("<p><em>(The document contains no displayable text or elements)</em></p>");
            }

            return sb.ToString();
        }

        private void RenderParagraph(XElement p, StringBuilder sb, XNamespace w, XNamespace a, XNamespace r, Dictionary<string, string> imageMap)
        {
            string pStyle = p.Element(w + "pPr")?.Element(w + "pStyle")?.Attribute(w + "val")?.Value;
            string jc = p.Element(w + "pPr")?.Element(w + "jc")?.Attribute(w + "val")?.Value;

            string tag = "p";
            if (!string.IsNullOrEmpty(pStyle))
            {
                string s = pStyle.ToLowerInvariant();
                if (s.Contains("heading1") || s == "1") tag = "h1";
                else if (s.Contains("heading2") || s == "2") tag = "h2";
                else if (s.Contains("heading3") || s == "3") tag = "h3";
                else if (s.Contains("heading4") || s == "4") tag = "h4";
                else if (s.Contains("title")) tag = "h1";
                else if (s.Contains("subtitle")) tag = "h3";
            }

            string alignStyle = "";
            if (!string.IsNullOrEmpty(jc))
            {
                if (jc == "center") alignStyle = " style=\"text-align:center;\"";
                else if (jc == "right") alignStyle = " style=\"text-align:right;\"";
                else if (jc == "both") alignStyle = " style=\"text-align:justify;\"";
            }

            StringBuilder pText = new StringBuilder();

            foreach (XElement node in p.DescendantNodes().OfType<XElement>())
            {
                if (node.Name == w + "r")
                {
                    RenderRun(node, pText, w, a, r, imageMap);
                }
            }

            string inner = pText.ToString();
            if (string.IsNullOrWhiteSpace(inner))
            {
                sb.Append("<p style=\"min-height:1em;\">&nbsp;</p>");
            }
            else
            {
                sb.Append("<").Append(tag).Append(alignStyle).Append(">")
                  .Append(inner)
                  .Append("</").Append(tag).Append(">");
            }
        }

        private void RenderRun(XElement run, StringBuilder sb, XNamespace w, XNamespace a, XNamespace r, Dictionary<string, string> imageMap)
        {
            XElement rPr = run.Element(w + "rPr");
            bool isBold = rPr?.Element(w + "b") != null;
            bool isItalic = rPr?.Element(w + "i") != null;
            bool isUnderline = rPr?.Element(w + "u") != null;
            bool isStrike = rPr?.Element(w + "strike") != null;
            string color = rPr?.Element(w + "color")?.Attribute(w + "val")?.Value;

            StringBuilder runContent = new StringBuilder();

            foreach (XElement child in run.Elements())
            {
                if (child.Name == w + "t")
                {
                    runContent.Append(HttpUtility.HtmlEncode(child.Value));
                }
                else if (child.Name == w + "br")
                {
                    runContent.Append("<br />");
                }
                else if (child.Name == w + "drawing")
                {
                    var blip = child.Descendants(a + "blip").FirstOrDefault();
                    string embedId = blip?.Attribute(r + "embed")?.Value;
                    if (!string.IsNullOrEmpty(embedId) && imageMap.ContainsKey(embedId))
                    {
                        runContent.Append("<img src=\"").Append(imageMap[embedId]).Append("\" alt=\"Document Image\" />");
                    }
                }
            }

            string text = runContent.ToString();
            if (string.IsNullOrEmpty(text)) return;

            if (isBold) text = "<strong>" + text + "</strong>";
            if (isItalic) text = "<em>" + text + "</em>";
            if (isUnderline) text = "<u>" + text + "</u>";
            if (isStrike) text = "<del>" + text + "</del>";
            if (!string.IsNullOrEmpty(color) && color != "auto")
            {
                text = "<span style=\"color:#" + color + ";\">" + text + "</span>";
            }

            sb.Append(text);
        }

        private void RenderTable(XElement tbl, StringBuilder sb, XNamespace w, XNamespace a, XNamespace r, Dictionary<string, string> imageMap)
        {
            sb.Append("<table>");
            foreach (XElement tr in tbl.Elements(w + "tr"))
            {
                sb.Append("<tr>");
                foreach (XElement tc in tr.Elements(w + "tc"))
                {
                    sb.Append("<td>");
                    foreach (XElement p in tc.Elements(w + "p"))
                    {
                        RenderParagraph(p, sb, w, a, r, imageMap);
                    }
                    sb.Append("</td>");
                }
                sb.Append("</tr>");
            }
            sb.Append("</table>");
        }

        /// <summary>
        /// Converts older binary .doc format by extracting readable text strings
        /// into structured HTML paragraphs.
        /// </summary>
        private string ConvertDocToHtml(string filePath)
        {
            StringBuilder sb = new StringBuilder();
            try
            {
                byte[] bytes = File.ReadAllBytes(filePath);

                // Try UTF-16LE text extraction (common in binary Word .doc streams)
                List<string> lines = new List<string>();
                StringBuilder cur = new StringBuilder();

                for (int i = 0; i < bytes.Length - 1; i += 2)
                {
                    char c = (char)(bytes[i] | (bytes[i + 1] << 8));
                    if (c == '\r' || c == '\n')
                    {
                        if (cur.Length > 0)
                        {
                            string s = cur.ToString().Trim();
                            if (s.Length > 2) lines.Add(s);
                            cur.Clear();
                        }
                    }
                    else if (c >= 32 && c <= 126 || c >= 160)
                    {
                        cur.Append(c);
                    }
                    else
                    {
                        if (cur.Length > 0)
                        {
                            string s = cur.ToString().Trim();
                            if (s.Length > 4) lines.Add(s);
                            cur.Clear();
                        }
                    }
                }

                if (cur.Length > 4) lines.Add(cur.ToString().Trim());

                // If UTF-16 did not yield enough lines, fallback to ASCII scan
                if (lines.Count < 3)
                {
                    lines.Clear();
                    cur.Clear();
                    for (int i = 0; i < bytes.Length; i++)
                    {
                        byte b = bytes[i];
                        if (b == '\r' || b == '\n')
                        {
                            if (cur.Length > 0)
                            {
                                string s = cur.ToString().Trim();
                                if (s.Length > 2) lines.Add(s);
                                cur.Clear();
                            }
                        }
                        else if (b >= 32 && b <= 126)
                        {
                            cur.Append((char)b);
                        }
                        else
                        {
                            if (cur.Length > 0)
                            {
                                string s = cur.ToString().Trim();
                                if (s.Length > 4) lines.Add(s);
                                cur.Clear();
                            }
                        }
                    }
                    if (cur.Length > 4) lines.Add(cur.ToString().Trim());
                }

                foreach (string line in lines)
                {
                    sb.Append("<p>").Append(HttpUtility.HtmlEncode(line)).Append("</p>");
                }
            }
            catch (Exception ex)
            {
                sb.Append("<p style='color:#b91c1c;'>Error reading .doc content: ").Append(HttpUtility.HtmlEncode(ex.Message)).Append("</p>");
            }

            if (sb.Length == 0)
            {
                sb.Append("<p><em>(Unable to extract plain text from .doc file)</em></p>");
            }

            return sb.ToString();
        }
    }
}
