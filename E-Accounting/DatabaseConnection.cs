using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Mail;
using System.Security.Cryptography;
using System.Text;

namespace E_Accounting
{
    /// <summary>
    /// Global Database Connection and ADO.NET Helper class for E-Accounting.
    /// Provides global access to the SQL Server LocalDB (.mdf) database connection,
    /// standard CRUD helper methods, and secure SHA-256 password hashing.
    /// Follows the RK University CE545 syllabus and evaluation rubrics.
    /// </summary>
    public static class DatabaseConnection
    {
        /// <summary>
        /// Global connection string reading from Web.config (EAccountingConnectionString).
        /// Points to |DataDirectory|\E_Accounting.mdf in App_Data.
        /// </summary>
        public static string ConnectionString
        {
            get
            {
                string connStr = ConfigurationManager.ConnectionStrings["EAccountingConnectionString"]?.ConnectionString;
                if (string.IsNullOrEmpty(connStr))
                {
                    connStr = @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\E_Accounting.mdf;Integrated Security=True;Connect Timeout=30";
                }
                return connStr;
            }
        }

        /// <summary>
        /// Global connection variable that returns a ready SqlConnection object for CRUD operations.
        /// Can be used directly in any code-behind file: using (SqlConnection con = DatabaseConnection.con) { ... }
        /// </summary>
        public static SqlConnection con
        {
            get
            {
                return new SqlConnection(ConnectionString);
            }
        }

        /// <summary>
        /// Creates, opens and returns an active SqlConnection object.
        /// </summary>
        public static SqlConnection GetConnection()
        {
            SqlConnection connection = new SqlConnection(ConnectionString);
            if (connection.State != ConnectionState.Open)
            {
                connection.Open();
            }
            return connection;
        }

        /// <summary>
        /// Connected Model: Executes an INSERT, UPDATE, or DELETE query and returns rows affected.
        /// </summary>
        public static int ExecuteNonQuery(string query, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(ConnectionString))
            {
                using (SqlCommand cmd = new SqlCommand(query, connection))
                {
                    if (parameters != null && parameters.Length > 0)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    connection.Open();
                    return cmd.ExecuteNonQuery();
                }
            }
        }

        /// <summary>
        /// Connected Model: Executes a query and returns a single scalar value (e.g. COUNT, SCOPE_IDENTITY).
        /// </summary>
        public static object ExecuteScalar(string query, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(ConnectionString))
            {
                using (SqlCommand cmd = new SqlCommand(query, connection))
                {
                    if (parameters != null && parameters.Length > 0)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    connection.Open();
                    return cmd.ExecuteScalar();
                }
            }
        }

        /// <summary>
        /// Disconnected Model: Executes a SELECT query using SqlDataAdapter and fills a DataTable.
        /// </summary>
        public static DataTable ExecuteDataTable(string query, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(ConnectionString))
            {
                using (SqlCommand cmd = new SqlCommand(query, connection))
                {
                    if (parameters != null && parameters.Length > 0)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        adapter.Fill(dt);
                        return dt;
                    }
                }
            }
        }

        /// <summary>
        /// Disconnected Model alias for ExecuteDataTable.
        /// </summary>
        public static DataTable GetDataTable(string query, params SqlParameter[] parameters)
        {
            return ExecuteDataTable(query, parameters);
        }

        /// <summary>
        /// Secure SHA-256 Password Hashing.
        /// Generates a 64-character lowercase hexadecimal hash.
        /// Stored safely in the database password_hash column.
        /// </summary>
        public static string HashPassword(string password)
        {
            if (string.IsNullOrEmpty(password))
            {
                return string.Empty;
            }

            using (SHA256 sha256 = SHA256.Create())
            {
                byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder builder = new StringBuilder();
                for (int i = 0; i < bytes.Length; i++)
                {
                    builder.Append(bytes[i].ToString("x2"));
                }
                return builder.ToString();
            }
        }

        /// <summary>
        /// Verifies an input plain-text password against the stored SHA-256 hash.
        /// </summary>
        public static bool VerifyPassword(string inputPassword, string storedHash)
        {
            if (string.IsNullOrEmpty(inputPassword) || string.IsNullOrEmpty(storedHash))
            {
                return false;
            }

            string inputHash = HashPassword(inputPassword);
            return string.Equals(inputHash, storedHash, StringComparison.OrdinalIgnoreCase);
        }

        /// <summary>
        /// Sends a 6-digit OTP email using System.Net.Mail.SmtpClient.
        /// If SMTP credentials are configured in Web.config, sends a real HTML email.
        /// Otherwise returns true gracefully for local testing and viva demonstration.
        /// </summary>
        public static bool SendOtpEmail(string toEmail, string otp, string userName = "User")
        {
            if (string.IsNullOrWhiteSpace(toEmail) || string.IsNullOrWhiteSpace(otp))
            {
                return false;
            }

            try
            {
                string host = ConfigurationManager.AppSettings["SmtpHost"] ?? "smtp.gmail.com";
                int port = 587;
                int.TryParse(ConfigurationManager.AppSettings["SmtpPort"], out port);
                if (port == 0) port = 587;

                string senderEmail = ConfigurationManager.AppSettings["SmtpEmail"];
                string senderPass = ConfigurationManager.AppSettings["SmtpPassword"];

                if (!string.IsNullOrEmpty(senderEmail) && !string.IsNullOrEmpty(senderPass))
                {
                    using (MailMessage mail = new MailMessage())
                    {
                        mail.From = new MailAddress(senderEmail, "E-Accounting Security");
                        mail.To.Add(toEmail);
                        mail.Subject = "Your E-Accounting Password Reset OTP: " + otp;
                        mail.IsBodyHtml = true;
                        mail.Body = $@"
<div style='font-family: Arial, Helvetica, sans-serif; max-width: 500px; margin: 0 auto; padding: 24px; border: 1px solid #E1E2E7; border-radius: 8px; background: #FFFFFF;'>
    <div style='text-align: center; margin-bottom: 20px;'>
        <div style='display: inline-block; width: 50px; height: 50px; line-height: 50px; background: #1F3B63; color: white; font-weight: bold; font-size: 24px; border-radius: 6px;'>EA</div>
        <h2 style='color: #1F3B63; margin-top: 10px; margin-bottom: 5px;'>Password Reset Request</h2>
    </div>
    <p style='color: #333333; font-size: 14px;'>Hello <strong>{userName}</strong>,</p>
    <p style='color: #555555; font-size: 14px; line-height: 1.5;'>We received a request to reset your password. Use the following 6-digit verification code to complete your password reset:</p>
    <div style='font-size: 30px; font-weight: 700; color: #1F3B63; letter-spacing: 6px; padding: 16px; background: #F0F4FA; text-align: center; border-radius: 6px; margin: 24px 0;'>
        {otp}
    </div>
    <p style='color: #777777; font-size: 12px; line-height: 1.4;'>This code is valid for <strong>15 minutes</strong>. If you did not request this code, you can safely ignore this email.</p>
    <hr style='border: none; border-top: 1px solid #EEEEEE; margin: 20px 0;' />
    <p style='color: #999999; font-size: 11px; text-align: center;'>&copy; 2026 E-ACCOUNTING. All rights reserved.</p>
</div>";

                        using (SmtpClient smtp = new SmtpClient(host, port))
                        {
                            smtp.EnableSsl = true;
                            smtp.UseDefaultCredentials = false;
                            smtp.Credentials = new NetworkCredential(senderEmail, senderPass);
                            smtp.Send(mail);
                        }
                    }
                    return true;
                }
                else
                {
                    // Development / local demo fallback
                    return true;
                }
            }
            catch (Exception)
            {
                // Graceful fallback for local development without active SMTP server
                return false;
            }
        }
    }
}
