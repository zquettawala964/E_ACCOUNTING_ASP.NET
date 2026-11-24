-- ============================================================
-- E-ACCOUNTING WEBSITE DATABASE
-- Microsoft SQL Server / LocalDB (T-SQL)
-- Converted from E_Accounting_MySQL_Database.sql
--
-- Target File: App_Data\E_Accounting.mdf
-- Connection String (Web.config):
--   Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\E_Accounting.mdf;Integrated Security=True;Connect Timeout=30
--
-- Notes on MySQL -> SQL Server Conversion:
--   1. BIGINT UNSIGNED AUTO_INCREMENT -> BIGINT IDENTITY(1,1)
--   2. VARCHAR / TEXT / LONGTEXT / CHAR -> NVARCHAR / NVARCHAR(MAX) / NCHAR
--   3. BOOLEAN -> BIT (0/1)
--   4. DATETIME -> DATETIME2(0) with SYSDATETIME() defaults
--   5. ENUM(...) -> NVARCHAR with CHECK (...) constraints
--   6. ON UPDATE CURRENT_TIMESTAMP -> AFTER UPDATE triggers (7 tables)
--   7. ON DELETE RESTRICT -> ON DELETE NO ACTION; ON UPDATE CASCADE omitted
--      on IDENTITY surrogate keys; secondary nullable FKs adjusted to
--      ON DELETE NO ACTION where SQL Server forbids multiple cascade paths.
--   8. INSERT IGNORE -> idempotent IF NOT EXISTS inserts.
-- ============================================================

SET NOCOUNT ON;
GO

-- ============================================================
-- 1. USERS, AUTHENTICATION AND PROFESSIONAL / CLIENT PROFILES
-- ============================================================

IF OBJECT_ID(N'dbo.users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.users (
        user_id BIGINT IDENTITY(1,1) NOT NULL,
        full_name NVARCHAR(150) NOT NULL,
        email NVARCHAR(190) NOT NULL,
        phone NVARCHAR(20) NULL,
        password_hash NVARCHAR(255) NOT NULL,
        user_type NVARCHAR(20) NOT NULL CONSTRAINT df_users_user_type DEFAULT (N'CLIENT'),
        profile_photo_path NVARCHAR(500) NULL,
        is_email_verified BIT NOT NULL CONSTRAINT df_users_is_email_verified DEFAULT (0),
        account_status NVARCHAR(20) NOT NULL CONSTRAINT df_users_account_status DEFAULT (N'PENDING'),
        last_login_at DATETIME2(0) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_users_created_at DEFAULT (SYSDATETIME()),
        updated_at DATETIME2(0) NOT NULL CONSTRAINT df_users_updated_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_users PRIMARY KEY CLUSTERED (user_id),
        CONSTRAINT uq_users_email UNIQUE (email),
        CONSTRAINT chk_users_user_type CHECK (user_type IN (N'CLIENT', N'CA', N'ADMIN')),
        CONSTRAINT chk_users_account_status CHECK (account_status IN (N'PENDING', N'ACTIVE', N'SUSPENDED', N'INACTIVE'))
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_users_type_status' AND object_id = OBJECT_ID(N'dbo.users'))
    CREATE NONCLUSTERED INDEX idx_users_type_status ON dbo.users (user_type, account_status);
GO

IF OBJECT_ID(N'dbo.trg_users_updated_at', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_users_updated_at;
GO
CREATE TRIGGER dbo.trg_users_updated_at
ON dbo.users
AFTER UPDATE
AS
BEGIN
    IF @@ROWCOUNT = 0 RETURN;
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    IF NOT UPDATE(updated_at)
    BEGIN
        UPDATE t
        SET updated_at = SYSDATETIME()
        FROM dbo.users t
        INNER JOIN inserted i ON t.user_id = i.user_id;
    END
END;
GO

IF OBJECT_ID(N'dbo.ca_profiles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ca_profiles (
        ca_profile_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id BIGINT NOT NULL,
        qualification NVARCHAR(255) NULL,
        professional_experience NVARCHAR(MAX) NULL,
        specialization NVARCHAR(255) NULL,
        firm_name NVARCHAR(180) NULL,
        firm_address NVARCHAR(MAX) NULL,
        membership_number NVARCHAR(80) NULL,
        alternate_contact NVARCHAR(20) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_ca_profiles_created_at DEFAULT (SYSDATETIME()),
        updated_at DATETIME2(0) NOT NULL CONSTRAINT df_ca_profiles_updated_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_ca_profiles PRIMARY KEY CLUSTERED (ca_profile_id),
        CONSTRAINT uq_ca_profiles_user UNIQUE (user_id),
        CONSTRAINT fk_ca_profiles_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF OBJECT_ID(N'dbo.trg_ca_profiles_updated_at', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_ca_profiles_updated_at;
GO
CREATE TRIGGER dbo.trg_ca_profiles_updated_at
ON dbo.ca_profiles
AFTER UPDATE
AS
BEGIN
    IF @@ROWCOUNT = 0 RETURN;
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    IF NOT UPDATE(updated_at)
    BEGIN
        UPDATE t
        SET updated_at = SYSDATETIME()
        FROM dbo.ca_profiles t
        INNER JOIN inserted i ON t.ca_profile_id = i.ca_profile_id;
    END
END;
GO

IF OBJECT_ID(N'dbo.client_profiles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.client_profiles (
        client_profile_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id BIGINT NOT NULL,
        date_of_birth DATE NULL,
        gender NVARCHAR(30) NULL,
        contact_person NVARCHAR(150) NULL,
        business_name NVARCHAR(180) NULL,
        business_type NVARCHAR(100) NULL,
        business_email NVARCHAR(190) NULL,
        business_phone NVARCHAR(20) NULL,
        gstin NVARCHAR(20) NULL,
        pan_number NVARCHAR(20) NULL,
        aadhaar_number NVARCHAR(20) NULL,
        business_address NVARCHAR(MAX) NULL,
        city NVARCHAR(100) NULL,
        state NVARCHAR(100) NULL,
        postal_code NVARCHAR(15) NULL,
        country NVARCHAR(100) NOT NULL CONSTRAINT df_client_profiles_country DEFAULT (N'India'),
        bank_name NVARCHAR(150) NULL,
        account_holder_name NVARCHAR(150) NULL,
        account_number_encrypted NVARCHAR(500) NULL,
        ifsc_code NVARCHAR(20) NULL,
        bank_branch NVARCHAR(150) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_client_profiles_created_at DEFAULT (SYSDATETIME()),
        updated_at DATETIME2(0) NOT NULL CONSTRAINT df_client_profiles_updated_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_client_profiles PRIMARY KEY CLUSTERED (client_profile_id),
        CONSTRAINT uq_client_profiles_user UNIQUE (user_id),
        CONSTRAINT fk_client_profiles_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_client_business_name' AND object_id = OBJECT_ID(N'dbo.client_profiles'))
    CREATE NONCLUSTERED INDEX idx_client_business_name ON dbo.client_profiles (business_name);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_client_gstin' AND object_id = OBJECT_ID(N'dbo.client_profiles'))
    CREATE NONCLUSTERED INDEX idx_client_gstin ON dbo.client_profiles (gstin);
GO

IF OBJECT_ID(N'dbo.trg_client_profiles_updated_at', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_client_profiles_updated_at;
GO
CREATE TRIGGER dbo.trg_client_profiles_updated_at
ON dbo.client_profiles
AFTER UPDATE
AS
BEGIN
    IF @@ROWCOUNT = 0 RETURN;
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    IF NOT UPDATE(updated_at)
    BEGIN
        UPDATE t
        SET updated_at = SYSDATETIME()
        FROM dbo.client_profiles t
        INNER JOIN inserted i ON t.client_profile_id = i.client_profile_id;
    END
END;
GO

-- A CA can manage multiple clients. A client can be assigned to a CA.
IF OBJECT_ID(N'dbo.ca_clients', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ca_clients (
        ca_client_id BIGINT IDENTITY(1,1) NOT NULL,
        ca_user_id BIGINT NOT NULL,
        client_user_id BIGINT NOT NULL,
        assigned_at DATETIME2(0) NOT NULL CONSTRAINT df_ca_clients_assigned_at DEFAULT (SYSDATETIME()),
        assignment_status NVARCHAR(20) NOT NULL CONSTRAINT df_ca_clients_status DEFAULT (N'ACTIVE'),
        notes NVARCHAR(MAX) NULL,
        CONSTRAINT pk_ca_clients PRIMARY KEY CLUSTERED (ca_client_id),
        CONSTRAINT uq_ca_client UNIQUE (ca_user_id, client_user_id),
        CONSTRAINT chk_ca_clients_status CHECK (assignment_status IN (N'ACTIVE', N'INACTIVE')),
        CONSTRAINT fk_ca_clients_ca FOREIGN KEY (ca_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_ca_clients_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_ca_clients_client' AND object_id = OBJECT_ID(N'dbo.ca_clients'))
    CREATE NONCLUSTERED INDEX idx_ca_clients_client ON dbo.ca_clients (client_user_id);
GO

-- Email verification and one-time codes for client and CA registration/login.
IF OBJECT_ID(N'dbo.verification_codes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.verification_codes (
        verification_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id BIGINT NOT NULL,
        code_hash NVARCHAR(255) NOT NULL,
        purpose NVARCHAR(20) NOT NULL,
        expires_at DATETIME2(0) NOT NULL,
        verified_at DATETIME2(0) NULL,
        attempts INT NOT NULL CONSTRAINT df_verification_attempts DEFAULT (0),
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_verification_created_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_verification_codes PRIMARY KEY CLUSTERED (verification_id),
        CONSTRAINT chk_verification_purpose CHECK (purpose IN (N'REGISTRATION', N'LOGIN', N'PASSWORD_RESET')),
        CONSTRAINT chk_verification_attempts CHECK (attempts >= 0),
        CONSTRAINT fk_verification_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_verification_user_purpose' AND object_id = OBJECT_ID(N'dbo.verification_codes'))
    CREATE NONCLUSTERED INDEX idx_verification_user_purpose ON dbo.verification_codes (user_id, purpose, expires_at);
GO

IF OBJECT_ID(N'dbo.password_reset_tokens', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.password_reset_tokens (
        reset_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id BIGINT NOT NULL,
        token_hash NVARCHAR(255) NOT NULL,
        expires_at DATETIME2(0) NOT NULL,
        used_at DATETIME2(0) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_reset_created_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_password_reset_tokens PRIMARY KEY CLUSTERED (reset_id),
        CONSTRAINT fk_reset_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_reset_user_expiry' AND object_id = OBJECT_ID(N'dbo.password_reset_tokens'))
    CREATE NONCLUSTERED INDEX idx_reset_user_expiry ON dbo.password_reset_tokens (user_id, expires_at);
GO

-- ============================================================
-- 2. ACCOUNTING SERVICE CATALOGUE AND CLIENT SERVICE REQUESTS
-- ============================================================

IF OBJECT_ID(N'dbo.service_categories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.service_categories (
        category_id BIGINT IDENTITY(1,1) NOT NULL,
        category_name NVARCHAR(120) NOT NULL,
        description NVARCHAR(MAX) NULL,
        is_active BIT NOT NULL CONSTRAINT df_service_categories_active DEFAULT (1),
        CONSTRAINT pk_service_categories PRIMARY KEY CLUSTERED (category_id),
        CONSTRAINT uq_service_categories_name UNIQUE (category_name)
    );
END
GO

IF OBJECT_ID(N'dbo.services', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.services (
        service_id BIGINT IDENTITY(1,1) NOT NULL,
        category_id BIGINT NOT NULL,
        service_code NVARCHAR(40) NOT NULL,
        service_name NVARCHAR(180) NOT NULL,
        description NVARCHAR(MAX) NULL,
        base_fee DECIMAL(12,2) NOT NULL CONSTRAINT df_services_base_fee DEFAULT (0.00),
        is_active BIT NOT NULL CONSTRAINT df_services_active DEFAULT (1),
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_services_created_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_services PRIMARY KEY CLUSTERED (service_id),
        CONSTRAINT uq_services_code UNIQUE (service_code),
        CONSTRAINT fk_services_category FOREIGN KEY (category_id)
            REFERENCES dbo.service_categories(category_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_services_category_active' AND object_id = OBJECT_ID(N'dbo.services'))
    CREATE NONCLUSTERED INDEX idx_services_category_active ON dbo.services (category_id, is_active);
GO

IF OBJECT_ID(N'dbo.service_requests', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.service_requests (
        service_request_id BIGINT IDENTITY(1,1) NOT NULL,
        client_user_id BIGINT NOT NULL,
        ca_user_id BIGINT NULL,
        service_id BIGINT NOT NULL,
        request_title NVARCHAR(200) NULL,
        request_description NVARCHAR(MAX) NULL,
        financial_year NVARCHAR(20) NULL,
        assessment_year NVARCHAR(20) NULL,
        request_status NVARCHAR(30) NOT NULL CONSTRAINT df_service_req_status DEFAULT (N'REQUESTED'),
        requested_at DATETIME2(0) NOT NULL CONSTRAINT df_service_req_requested_at DEFAULT (SYSDATETIME()),
        started_at DATETIME2(0) NULL,
        completed_at DATETIME2(0) NULL,
        remarks NVARCHAR(MAX) NULL,
        CONSTRAINT pk_service_requests PRIMARY KEY CLUSTERED (service_request_id),
        CONSTRAINT chk_service_req_status CHECK (request_status IN (
            N'REQUESTED', N'DOCUMENTS_PENDING', N'UNDER_REVIEW',
            N'IN_PROGRESS', N'ON_HOLD', N'COMPLETED', N'REJECTED', N'CANCELLED'
        )),
        CONSTRAINT fk_service_req_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_service_req_ca FOREIGN KEY (ca_user_id)
            REFERENCES dbo.users(user_id) ON DELETE SET NULL ON UPDATE NO ACTION,
        CONSTRAINT fk_service_req_service FOREIGN KEY (service_id)
            REFERENCES dbo.services(service_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_service_req_client_status' AND object_id = OBJECT_ID(N'dbo.service_requests'))
    CREATE NONCLUSTERED INDEX idx_service_req_client_status ON dbo.service_requests (client_user_id, request_status);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_service_req_ca_status' AND object_id = OBJECT_ID(N'dbo.service_requests'))
    CREATE NONCLUSTERED INDEX idx_service_req_ca_status ON dbo.service_requests (ca_user_id, request_status);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_service_req_service' AND object_id = OBJECT_ID(N'dbo.service_requests'))
    CREATE NONCLUSTERED INDEX idx_service_req_service ON dbo.service_requests (service_id);
GO

IF OBJECT_ID(N'dbo.service_status_history', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.service_status_history (
        history_id BIGINT IDENTITY(1,1) NOT NULL,
        service_request_id BIGINT NOT NULL,
        changed_by_user_id BIGINT NULL,
        old_status NVARCHAR(40) NULL,
        new_status NVARCHAR(40) NOT NULL,
        remarks NVARCHAR(MAX) NULL,
        changed_at DATETIME2(0) NOT NULL CONSTRAINT df_service_history_changed_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_service_status_history PRIMARY KEY CLUSTERED (history_id),
        CONSTRAINT fk_service_history_request FOREIGN KEY (service_request_id)
            REFERENCES dbo.service_requests(service_request_id) ON DELETE CASCADE ON UPDATE NO ACTION,
        CONSTRAINT fk_service_history_user FOREIGN KEY (changed_by_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_service_history_request_date' AND object_id = OBJECT_ID(N'dbo.service_status_history'))
    CREATE NONCLUSTERED INDEX idx_service_history_request_date ON dbo.service_status_history (service_request_id, changed_at);
GO

-- ============================================================
-- 3. DOCUMENTS, DOCUMENT REQUESTS, VERIFICATION AND SHARING
-- ============================================================

IF OBJECT_ID(N'dbo.document_types', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.document_types (
        document_type_id BIGINT IDENTITY(1,1) NOT NULL,
        document_name NVARCHAR(120) NOT NULL,
        description NVARCHAR(MAX) NULL,
        is_active BIT NOT NULL CONSTRAINT df_document_types_active DEFAULT (1),
        CONSTRAINT pk_document_types PRIMARY KEY CLUSTERED (document_type_id),
        CONSTRAINT uq_document_types_name UNIQUE (document_name)
    );
END
GO

IF OBJECT_ID(N'dbo.documents', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.documents (
        document_id BIGINT IDENTITY(1,1) NOT NULL,
        client_user_id BIGINT NOT NULL,
        uploaded_by_user_id BIGINT NOT NULL,
        service_request_id BIGINT NULL,
        document_type_id BIGINT NULL,
        document_title NVARCHAR(200) NOT NULL,
        original_file_name NVARCHAR(255) NOT NULL,
        stored_file_path NVARCHAR(600) NOT NULL,
        mime_type NVARCHAR(120) NULL,
        file_size_bytes BIGINT NULL,
        document_source NVARCHAR(20) NOT NULL CONSTRAINT df_documents_source DEFAULT (N'CLIENT_UPLOAD'),
        document_status NVARCHAR(20) NOT NULL CONSTRAINT df_documents_status DEFAULT (N'PENDING'),
        version_number INT NOT NULL CONSTRAINT df_documents_version DEFAULT (1),
        uploaded_at DATETIME2(0) NOT NULL CONSTRAINT df_documents_uploaded_at DEFAULT (SYSDATETIME()),
        verified_by_user_id BIGINT NULL,
        verified_at DATETIME2(0) NULL,
        verification_remarks NVARCHAR(MAX) NULL,
        CONSTRAINT pk_documents PRIMARY KEY CLUSTERED (document_id),
        CONSTRAINT chk_documents_file_size CHECK (file_size_bytes IS NULL OR file_size_bytes >= 0),
        CONSTRAINT chk_documents_source CHECK (document_source IN (N'CLIENT_UPLOAD', N'CA_SHARED', N'SYSTEM')),
        CONSTRAINT chk_documents_status CHECK (document_status IN (N'PENDING', N'UNDER_REVIEW', N'VERIFIED', N'REJECTED', N'REQUESTED', N'ARCHIVED')),
        CONSTRAINT chk_documents_version CHECK (version_number >= 1),
        CONSTRAINT fk_documents_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_documents_uploader FOREIGN KEY (uploaded_by_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_documents_service FOREIGN KEY (service_request_id)
            REFERENCES dbo.service_requests(service_request_id) ON DELETE SET NULL ON UPDATE NO ACTION,
        CONSTRAINT fk_documents_type FOREIGN KEY (document_type_id)
            REFERENCES dbo.document_types(document_type_id) ON DELETE SET NULL ON UPDATE NO ACTION,
        CONSTRAINT fk_documents_verifier FOREIGN KEY (verified_by_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_documents_client_status' AND object_id = OBJECT_ID(N'dbo.documents'))
    CREATE NONCLUSTERED INDEX idx_documents_client_status ON dbo.documents (client_user_id, document_status);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_documents_service' AND object_id = OBJECT_ID(N'dbo.documents'))
    CREATE NONCLUSTERED INDEX idx_documents_service ON dbo.documents (service_request_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_documents_uploaded_at' AND object_id = OBJECT_ID(N'dbo.documents'))
    CREATE NONCLUSTERED INDEX idx_documents_uploaded_at ON dbo.documents (uploaded_at);
GO

IF OBJECT_ID(N'dbo.document_requests', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.document_requests (
        document_request_id BIGINT IDENTITY(1,1) NOT NULL,
        client_user_id BIGINT NOT NULL,
        ca_user_id BIGINT NOT NULL,
        service_request_id BIGINT NULL,
        document_type_id BIGINT NULL,
        requested_document_name NVARCHAR(180) NOT NULL,
        purpose_description NVARCHAR(MAX) NULL,
        request_status NVARCHAR(20) NOT NULL CONSTRAINT df_doc_req_status DEFAULT (N'REQUESTED'),
        requested_at DATETIME2(0) NOT NULL CONSTRAINT df_doc_req_requested_at DEFAULT (SYSDATETIME()),
        due_date DATE NULL,
        fulfilled_document_id BIGINT NULL,
        CONSTRAINT pk_document_requests PRIMARY KEY CLUSTERED (document_request_id),
        CONSTRAINT chk_doc_req_status CHECK (request_status IN (N'REQUESTED', N'SUBMITTED', N'ACCEPTED', N'REJECTED', N'CANCELLED')),
        CONSTRAINT fk_doc_req_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_doc_req_ca FOREIGN KEY (ca_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_doc_req_service FOREIGN KEY (service_request_id)
            REFERENCES dbo.service_requests(service_request_id) ON DELETE SET NULL ON UPDATE NO ACTION,
        CONSTRAINT fk_doc_req_type FOREIGN KEY (document_type_id)
            REFERENCES dbo.document_types(document_type_id) ON DELETE SET NULL ON UPDATE NO ACTION,
        CONSTRAINT fk_doc_req_fulfilled FOREIGN KEY (fulfilled_document_id)
            REFERENCES dbo.documents(document_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_doc_req_client_status' AND object_id = OBJECT_ID(N'dbo.document_requests'))
    CREATE NONCLUSTERED INDEX idx_doc_req_client_status ON dbo.document_requests (client_user_id, request_status);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_doc_req_ca_status' AND object_id = OBJECT_ID(N'dbo.document_requests'))
    CREATE NONCLUSTERED INDEX idx_doc_req_ca_status ON dbo.document_requests (ca_user_id, request_status);
GO

-- ============================================================
-- 4. SUPPORT TICKETS AND TICKET STATUS HISTORY
-- ============================================================

IF OBJECT_ID(N'dbo.tickets', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tickets (
        ticket_id BIGINT IDENTITY(1,1) NOT NULL,
        ticket_number NVARCHAR(40) NOT NULL,
        client_user_id BIGINT NOT NULL,
        raised_by_user_id BIGINT NOT NULL,
        assigned_ca_user_id BIGINT NULL,
        subject NVARCHAR(200) NOT NULL,
        category NVARCHAR(20) NOT NULL CONSTRAINT df_tickets_category DEFAULT (N'OTHER'),
        description NVARCHAR(MAX) NOT NULL,
        priority NVARCHAR(20) NOT NULL CONSTRAINT df_tickets_priority DEFAULT (N'MEDIUM'),
        ticket_status NVARCHAR(30) NOT NULL CONSTRAINT df_tickets_status DEFAULT (N'OPEN'),
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_tickets_created_at DEFAULT (SYSDATETIME()),
        updated_at DATETIME2(0) NOT NULL CONSTRAINT df_tickets_updated_at DEFAULT (SYSDATETIME()),
        resolved_at DATETIME2(0) NULL,
        CONSTRAINT pk_tickets PRIMARY KEY CLUSTERED (ticket_id),
        CONSTRAINT uq_tickets_number UNIQUE (ticket_number),
        CONSTRAINT chk_tickets_category CHECK (category IN (N'TAX', N'PAYROLL', N'BILLING', N'ACCOUNT', N'TECHNICAL', N'OTHER')),
        CONSTRAINT chk_tickets_priority CHECK (priority IN (N'LOW', N'MEDIUM', N'HIGH', N'URGENT')),
        CONSTRAINT chk_tickets_status CHECK (ticket_status IN (N'OPEN', N'IN_PROGRESS', N'WAITING_FOR_CLIENT', N'RESOLVED', N'CLOSED', N'REJECTED')),
        CONSTRAINT fk_tickets_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_tickets_raiser FOREIGN KEY (raised_by_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_tickets_ca FOREIGN KEY (assigned_ca_user_id)
            REFERENCES dbo.users(user_id) ON DELETE SET NULL ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_tickets_client_status' AND object_id = OBJECT_ID(N'dbo.tickets'))
    CREATE NONCLUSTERED INDEX idx_tickets_client_status ON dbo.tickets (client_user_id, ticket_status);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_tickets_ca_status' AND object_id = OBJECT_ID(N'dbo.tickets'))
    CREATE NONCLUSTERED INDEX idx_tickets_ca_status ON dbo.tickets (assigned_ca_user_id, ticket_status);
GO

IF OBJECT_ID(N'dbo.trg_tickets_updated_at', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_tickets_updated_at;
GO
CREATE TRIGGER dbo.trg_tickets_updated_at
ON dbo.tickets
AFTER UPDATE
AS
BEGIN
    IF @@ROWCOUNT = 0 RETURN;
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    IF NOT UPDATE(updated_at)
    BEGIN
        UPDATE t
        SET updated_at = SYSDATETIME()
        FROM dbo.tickets t
        INNER JOIN inserted i ON t.ticket_id = i.ticket_id;
    END
END;
GO

IF OBJECT_ID(N'dbo.ticket_status_history', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ticket_status_history (
        ticket_history_id BIGINT IDENTITY(1,1) NOT NULL,
        ticket_id BIGINT NOT NULL,
        changed_by_user_id BIGINT NULL,
        old_status NVARCHAR(40) NULL,
        new_status NVARCHAR(40) NOT NULL,
        comment NVARCHAR(MAX) NULL,
        changed_at DATETIME2(0) NOT NULL CONSTRAINT df_ticket_history_changed_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_ticket_status_history PRIMARY KEY CLUSTERED (ticket_history_id),
        CONSTRAINT fk_ticket_history_ticket FOREIGN KEY (ticket_id)
            REFERENCES dbo.tickets(ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
        CONSTRAINT fk_ticket_history_user FOREIGN KEY (changed_by_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_ticket_history_ticket_date' AND object_id = OBJECT_ID(N'dbo.ticket_status_history'))
    CREATE NONCLUSTERED INDEX idx_ticket_history_ticket_date ON dbo.ticket_status_history (ticket_id, changed_at);
GO

-- ============================================================
-- 5. APPOINTMENTS AND CALENDAR EVENTS
-- ============================================================

IF OBJECT_ID(N'dbo.appointments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.appointments (
        appointment_id BIGINT IDENTITY(1,1) NOT NULL,
        client_user_id BIGINT NOT NULL,
        ca_user_id BIGINT NULL,
        service_id BIGINT NULL,
        appointment_type NVARCHAR(120) NOT NULL,
        appointment_date DATE NOT NULL,
        start_time TIME(0) NOT NULL,
        end_time TIME(0) NULL,
        reason NVARCHAR(MAX) NULL,
        meeting_mode NVARCHAR(20) NOT NULL CONSTRAINT df_appointments_mode DEFAULT (N'ONLINE'),
        meeting_link NVARCHAR(500) NULL,
        appointment_status NVARCHAR(20) NOT NULL CONSTRAINT df_appointments_status DEFAULT (N'REQUESTED'),
        ca_remarks NVARCHAR(MAX) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_appointments_created_at DEFAULT (SYSDATETIME()),
        updated_at DATETIME2(0) NOT NULL CONSTRAINT df_appointments_updated_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_appointments PRIMARY KEY CLUSTERED (appointment_id),
        CONSTRAINT chk_appointments_mode CHECK (meeting_mode IN (N'IN_PERSON', N'ONLINE', N'PHONE')),
        CONSTRAINT chk_appointments_status CHECK (appointment_status IN (N'REQUESTED', N'UPCOMING', N'CONFIRMED', N'RESCHEDULED', N'REJECTED', N'COMPLETED', N'CANCELLED')),
        CONSTRAINT fk_appointments_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_appointments_ca FOREIGN KEY (ca_user_id)
            REFERENCES dbo.users(user_id) ON DELETE SET NULL ON UPDATE NO ACTION,
        CONSTRAINT fk_appointments_service FOREIGN KEY (service_id)
            REFERENCES dbo.services(service_id) ON DELETE SET NULL ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_appointments_client_date' AND object_id = OBJECT_ID(N'dbo.appointments'))
    CREATE NONCLUSTERED INDEX idx_appointments_client_date ON dbo.appointments (client_user_id, appointment_date);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_appointments_ca_date' AND object_id = OBJECT_ID(N'dbo.appointments'))
    CREATE NONCLUSTERED INDEX idx_appointments_ca_date ON dbo.appointments (ca_user_id, appointment_date);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_appointments_status' AND object_id = OBJECT_ID(N'dbo.appointments'))
    CREATE NONCLUSTERED INDEX idx_appointments_status ON dbo.appointments (appointment_status);
GO

IF OBJECT_ID(N'dbo.trg_appointments_updated_at', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_appointments_updated_at;
GO
CREATE TRIGGER dbo.trg_appointments_updated_at
ON dbo.appointments
AFTER UPDATE
AS
BEGIN
    IF @@ROWCOUNT = 0 RETURN;
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    IF NOT UPDATE(updated_at)
    BEGIN
        UPDATE t
        SET updated_at = SYSDATETIME()
        FROM dbo.appointments t
        INNER JOIN inserted i ON t.appointment_id = i.appointment_id;
    END
END;
GO

IF OBJECT_ID(N'dbo.calendar_events', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.calendar_events (
        event_id BIGINT IDENTITY(1,1) NOT NULL,
        owner_user_id BIGINT NOT NULL,
        client_user_id BIGINT NULL,
        service_request_id BIGINT NULL,
        event_title NVARCHAR(200) NOT NULL,
        event_type NVARCHAR(30) NOT NULL CONSTRAINT df_events_type DEFAULT (N'OTHER'),
        event_description NVARCHAR(MAX) NULL,
        start_datetime DATETIME2(0) NOT NULL,
        end_datetime DATETIME2(0) NULL,
        reminder_at DATETIME2(0) NULL,
        event_status NVARCHAR(20) NOT NULL CONSTRAINT df_events_status DEFAULT (N'SCHEDULED'),
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_events_created_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_calendar_events PRIMARY KEY CLUSTERED (event_id),
        CONSTRAINT chk_events_type CHECK (event_type IN (
            N'GST_DUE_DATE', N'TAX_DUE_DATE', N'PAYMENT_DUE_DATE',
            N'PAYROLL', N'AUDIT_REVIEW', N'APPOINTMENT', N'OTHER'
        )),
        CONSTRAINT chk_events_status CHECK (event_status IN (N'SCHEDULED', N'COMPLETED', N'CANCELLED')),
        CONSTRAINT fk_events_owner FOREIGN KEY (owner_user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION,
        CONSTRAINT fk_events_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_events_service FOREIGN KEY (service_request_id)
            REFERENCES dbo.service_requests(service_request_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_events_owner_datetime' AND object_id = OBJECT_ID(N'dbo.calendar_events'))
    CREATE NONCLUSTERED INDEX idx_events_owner_datetime ON dbo.calendar_events (owner_user_id, start_datetime);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_events_client_datetime' AND object_id = OBJECT_ID(N'dbo.calendar_events'))
    CREATE NONCLUSTERED INDEX idx_events_client_datetime ON dbo.calendar_events (client_user_id, start_datetime);
GO

-- ============================================================
-- 6. PAYMENTS
-- ============================================================

IF OBJECT_ID(N'dbo.payments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.payments (
        payment_id BIGINT IDENTITY(1,1) NOT NULL,
        client_user_id BIGINT NOT NULL,
        ca_user_id BIGINT NULL,
        service_request_id BIGINT NULL,
        payment_number NVARCHAR(50) NOT NULL,
        transaction_id NVARCHAR(150) NULL,
        payment_method NVARCHAR(20) NOT NULL CONSTRAINT df_payments_method DEFAULT (N'OTHER'),
        subtotal DECIMAL(12,2) NOT NULL CONSTRAINT df_payments_subtotal DEFAULT (0.00),
        tax_amount DECIMAL(12,2) NOT NULL CONSTRAINT df_payments_tax DEFAULT (0.00),
        discount_amount DECIMAL(12,2) NOT NULL CONSTRAINT df_payments_discount DEFAULT (0.00),
        total_amount DECIMAL(12,2) NOT NULL,
        currency NCHAR(3) NOT NULL CONSTRAINT df_payments_currency DEFAULT (N'INR'),
        payment_status NVARCHAR(20) NOT NULL CONSTRAINT df_payments_status DEFAULT (N'PENDING'),
        payment_date DATETIME2(0) NULL,
        remarks NVARCHAR(MAX) NULL,
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_payments_created_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_payments PRIMARY KEY CLUSTERED (payment_id),
        CONSTRAINT uq_payments_number UNIQUE (payment_number),
        CONSTRAINT chk_payments_method CHECK (payment_method IN (N'CASH', N'UPI', N'CARD', N'NET_BANKING', N'BANK_TRANSFER', N'OTHER')),
        CONSTRAINT chk_payments_status CHECK (payment_status IN (N'PENDING', N'PROCESSING', N'COMPLETED', N'FAILED', N'REFUNDED', N'CANCELLED')),
        CONSTRAINT fk_payments_client FOREIGN KEY (client_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT fk_payments_ca FOREIGN KEY (ca_user_id)
            REFERENCES dbo.users(user_id) ON DELETE SET NULL ON UPDATE NO ACTION,
        CONSTRAINT fk_payments_service_req FOREIGN KEY (service_request_id)
            REFERENCES dbo.service_requests(service_request_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_payments_client_status' AND object_id = OBJECT_ID(N'dbo.payments'))
    CREATE NONCLUSTERED INDEX idx_payments_client_status ON dbo.payments (client_user_id, payment_status);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_payments_date' AND object_id = OBJECT_ID(N'dbo.payments'))
    CREATE NONCLUSTERED INDEX idx_payments_date ON dbo.payments (payment_date);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_payments_transaction' AND object_id = OBJECT_ID(N'dbo.payments'))
    CREATE NONCLUSTERED INDEX idx_payments_transaction ON dbo.payments (transaction_id);
GO

-- ============================================================
-- 7. NOTIFICATIONS AND USER NOTIFICATION PREFERENCES
-- ============================================================

IF OBJECT_ID(N'dbo.notifications', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.notifications (
        notification_id BIGINT IDENTITY(1,1) NOT NULL,
        created_by_user_id BIGINT NULL,
        notification_title NVARCHAR(200) NOT NULL,
        notification_message NVARCHAR(MAX) NOT NULL,
        notification_type NVARCHAR(20) NOT NULL CONSTRAINT df_notifications_type DEFAULT (N'GENERAL'),
        target_audience NVARCHAR(30) NOT NULL CONSTRAINT df_notifications_audience DEFAULT (N'INDIVIDUAL_USER'),
        scheduled_at DATETIME2(0) NULL,
        sent_at DATETIME2(0) NULL,
        notification_status NVARCHAR(20) NOT NULL CONSTRAINT df_notifications_status DEFAULT (N'DRAFT'),
        created_at DATETIME2(0) NOT NULL CONSTRAINT df_notifications_created_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_notifications PRIMARY KEY CLUSTERED (notification_id),
        CONSTRAINT chk_notifications_type CHECK (notification_type IN (N'DOCUMENT', N'TICKET', N'APPOINTMENT', N'PAYMENT', N'SERVICE', N'GENERAL', N'SYSTEM')),
        CONSTRAINT chk_notifications_audience CHECK (target_audience IN (N'ALL_CLIENTS', N'SELECTED_CLIENTS', N'ALL_CA', N'INDIVIDUAL_USER')),
        CONSTRAINT chk_notifications_status CHECK (notification_status IN (N'DRAFT', N'SCHEDULED', N'SENT', N'CANCELLED')),
        CONSTRAINT fk_notifications_creator FOREIGN KEY (created_by_user_id)
            REFERENCES dbo.users(user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_notifications_schedule_status' AND object_id = OBJECT_ID(N'dbo.notifications'))
    CREATE NONCLUSTERED INDEX idx_notifications_schedule_status ON dbo.notifications (scheduled_at, notification_status);
GO

IF OBJECT_ID(N'dbo.notification_recipients', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.notification_recipients (
        recipient_id BIGINT IDENTITY(1,1) NOT NULL,
        notification_id BIGINT NOT NULL,
        user_id BIGINT NOT NULL,
        delivered_at DATETIME2(0) NULL,
        read_at DATETIME2(0) NULL,
        delivery_status NVARCHAR(20) NOT NULL CONSTRAINT df_recipient_status DEFAULT (N'PENDING'),
        CONSTRAINT pk_notification_recipients PRIMARY KEY CLUSTERED (recipient_id),
        CONSTRAINT uq_notification_recipient UNIQUE (notification_id, user_id),
        CONSTRAINT chk_recipient_status CHECK (delivery_status IN (N'PENDING', N'DELIVERED', N'FAILED')),
        CONSTRAINT fk_recipient_notification FOREIGN KEY (notification_id)
            REFERENCES dbo.notifications(notification_id) ON DELETE CASCADE ON UPDATE NO ACTION,
        CONSTRAINT fk_recipient_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_recipient_user_read' AND object_id = OBJECT_ID(N'dbo.notification_recipients'))
    CREATE NONCLUSTERED INDEX idx_recipient_user_read ON dbo.notification_recipients (user_id, read_at);
GO

IF OBJECT_ID(N'dbo.notification_settings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.notification_settings (
        setting_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id BIGINT NOT NULL,
        document_alerts BIT NOT NULL CONSTRAINT df_notif_settings_doc DEFAULT (1),
        ticket_updates BIT NOT NULL CONSTRAINT df_notif_settings_ticket DEFAULT (1),
        appointment_reminders BIT NOT NULL CONSTRAINT df_notif_settings_appt DEFAULT (1),
        payment_alerts BIT NOT NULL CONSTRAINT df_notif_settings_payment DEFAULT (1),
        service_updates BIT NOT NULL CONSTRAINT df_notif_settings_service DEFAULT (1),
        email_notifications BIT NOT NULL CONSTRAINT df_notif_settings_email DEFAULT (1),
        updated_at DATETIME2(0) NOT NULL CONSTRAINT df_notif_settings_updated_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_notification_settings PRIMARY KEY CLUSTERED (setting_id),
        CONSTRAINT uq_notification_settings_user UNIQUE (user_id),
        CONSTRAINT fk_notification_settings_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF OBJECT_ID(N'dbo.trg_notification_settings_updated_at', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_notification_settings_updated_at;
GO
CREATE TRIGGER dbo.trg_notification_settings_updated_at
ON dbo.notification_settings
AFTER UPDATE
AS
BEGIN
    IF @@ROWCOUNT = 0 RETURN;
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    IF NOT UPDATE(updated_at)
    BEGIN
        UPDATE t
        SET updated_at = SYSDATETIME()
        FROM dbo.notification_settings t
        INNER JOIN inserted i ON t.setting_id = i.setting_id;
    END
END;
GO

-- ============================================================
-- 8. FEEDBACK, RATINGS AND INFORMATION / HELP CONTENT
-- ============================================================

IF OBJECT_ID(N'dbo.feedback', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.feedback (
        feedback_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id BIGINT NOT NULL,
        feedback_category NVARCHAR(20) NOT NULL CONSTRAINT df_feedback_category DEFAULT (N'GENERAL'),
        subject NVARCHAR(200) NULL,
        comments NVARCHAR(MAX) NOT NULL,
        feedback_status NVARCHAR(20) NOT NULL CONSTRAINT df_feedback_status DEFAULT (N'SUBMITTED'),
        submitted_at DATETIME2(0) NOT NULL CONSTRAINT df_feedback_submitted_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_feedback PRIMARY KEY CLUSTERED (feedback_id),
        CONSTRAINT chk_feedback_category CHECK (feedback_category IN (N'SUGGESTION', N'BUG_REPORT', N'SERVICE', N'SUPPORT', N'GENERAL', N'OTHER')),
        CONSTRAINT chk_feedback_status CHECK (feedback_status IN (N'SUBMITTED', N'UNDER_REVIEW', N'RESPONDED', N'CLOSED')),
        CONSTRAINT fk_feedback_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_feedback_status_date' AND object_id = OBJECT_ID(N'dbo.feedback'))
    CREATE NONCLUSTERED INDEX idx_feedback_status_date ON dbo.feedback (feedback_status, submitted_at);
GO

IF OBJECT_ID(N'dbo.ratings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ratings (
        rating_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id BIGINT NOT NULL,
        rating TINYINT NOT NULL,
        comments NVARCHAR(MAX) NULL,
        rated_at DATETIME2(0) NOT NULL CONSTRAINT df_ratings_rated_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_ratings PRIMARY KEY CLUSTERED (rating_id),
        CONSTRAINT chk_rating_range CHECK (rating BETWEEN 1 AND 5),
        CONSTRAINT fk_ratings_user FOREIGN KEY (user_id)
            REFERENCES dbo.users(user_id) ON DELETE CASCADE ON UPDATE NO ACTION
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_ratings_date' AND object_id = OBJECT_ID(N'dbo.ratings'))
    CREATE NONCLUSTERED INDEX idx_ratings_date ON dbo.ratings (rated_at);
GO

IF OBJECT_ID(N'dbo.help_articles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.help_articles (
        article_id BIGINT IDENTITY(1,1) NOT NULL,
        audience NVARCHAR(10) NOT NULL CONSTRAINT df_help_audience DEFAULT (N'BOTH'),
        content_type NVARCHAR(20) NOT NULL,
        title NVARCHAR(220) NOT NULL,
        content NVARCHAR(MAX) NULL,
        display_order INT NOT NULL CONSTRAINT df_help_display_order DEFAULT (0),
        is_published BIT NOT NULL CONSTRAINT df_help_is_published DEFAULT (1),
        updated_at DATETIME2(0) NOT NULL CONSTRAINT df_help_updated_at DEFAULT (SYSDATETIME()),
        CONSTRAINT pk_help_articles PRIMARY KEY CLUSTERED (article_id),
        CONSTRAINT chk_help_audience CHECK (audience IN (N'CLIENT', N'CA', N'BOTH')),
        CONSTRAINT chk_help_content_type CHECK (content_type IN (N'FAQ', N'USER_GUIDE', N'CONTACT', N'ABOUT', N'TERMS', N'PRIVACY'))
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'idx_help_audience_type' AND object_id = OBJECT_ID(N'dbo.help_articles'))
    CREATE NONCLUSTERED INDEX idx_help_audience_type ON dbo.help_articles (audience, content_type, is_published);
GO

IF OBJECT_ID(N'dbo.trg_help_articles_updated_at', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_help_articles_updated_at;
GO
CREATE TRIGGER dbo.trg_help_articles_updated_at
ON dbo.help_articles
AFTER UPDATE
AS
BEGIN
    IF @@ROWCOUNT = 0 RETURN;
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    IF NOT UPDATE(updated_at)
    BEGIN
        UPDATE t
        SET updated_at = SYSDATETIME()
        FROM dbo.help_articles t
        INNER JOIN inserted i ON t.article_id = i.article_id;
    END
END;
GO

-- ============================================================
-- 9. INITIAL LOOKUP DATA
-- ============================================================

INSERT INTO dbo.service_categories (category_name, description)
SELECT v.category_name, v.description
FROM (VALUES
    (N'PAN Card', N'PAN card related services'),
    (N'MSME Registration', N'MSME registration services'),
    (N'Account Management', N'Accounting and account management services'),
    (N'Income Tax Return', N'Income Tax Return filing services'),
    (N'GST Return', N'GST return filing services'),
    (N'TDS Return', N'Tax Deducted at Source return filing and correction'),
    (N'TCS Return', N'Tax Collected at Source return filing and compliance')
) AS v(category_name, description)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.service_categories sc WHERE sc.category_name = v.category_name
);
GO

INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee)
SELECT sc.category_id, v.service_code, v.service_name, v.description, v.base_fee
FROM (VALUES
    (N'PAN Card',           N'PAN-NEW',    N'PAN Card Application',  N'PAN card application service',                0.00),
    (N'MSME Registration',  N'MSME-REG',   N'MSME Registration',     N'MSME registration service',                   0.00),
    (N'Account Management', N'ACC-MGMT',   N'Account Management',    N'Professional account management service',     0.00),
    (N'Income Tax Return',  N'ITR-1',      N'ITR-1 Filing',          N'Income Tax Return filing option ITR-1',       0.00),
    (N'Income Tax Return',  N'ITR-2',      N'ITR-2 Filing',          N'Income Tax Return filing option ITR-2',       0.00),
    (N'Income Tax Return',  N'ITR-3',      N'ITR-3 Filing',          N'Income Tax Return filing option ITR-3',       0.00),
    (N'Income Tax Return',  N'ITR-4',      N'ITR-4 Filing',          N'Income Tax Return filing option ITR-4',       0.00),
    (N'Income Tax Return',  N'ITR-5',      N'ITR-5 Filing',          N'Income Tax Return filing option ITR-5',       0.00),
    (N'Income Tax Return',  N'ITR-6',      N'ITR-6 Filing',          N'Income Tax Return filing option ITR-6',       0.00),
    (N'GST Return',         N'GSTR-1',     N'GSTR-1 Filing',         N'GST outward supplies return',                 0.00),
    (N'GST Return',         N'GSTR-3B',    N'GSTR-3B Filing',        N'GST summary return',                          0.00),
    (N'GST Return',         N'GSTR-9',     N'GSTR-9 Filing',         N'Annual GST return',                           0.00),
    (N'TDS Return',         N'TDS-RETURN', N'TDS Return Filing',     N'TDS return filing and correction service',    0.00),
    (N'TCS Return',         N'TCS-RETURN', N'TCS Return Filing',     N'TCS return filing and compliance service',    0.00)
) AS v(category_name, service_code, service_name, description, base_fee)
INNER JOIN dbo.service_categories sc
    ON sc.category_name = v.category_name
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.services s WHERE s.service_code = v.service_code
);
GO

INSERT INTO dbo.document_types (document_name, description)
SELECT v.document_name, v.description
FROM (VALUES
    (N'Aadhaar Card',             N'Aadhaar identity document'),
    (N'PAN Card',                 N'PAN identity document'),
    (N'GST Filing Sheet',         N'GST filing related document'),
    (N'Income Tax Filing Sheet',  N'Income Tax filing related document'),
    (N'Bank Statement',           N'Bank account statement'),
    (N'Business Registration',    N'Business registration proof'),
    (N'Other',                    N'Other supporting document')
) AS v(document_name, description)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.document_types dt WHERE dt.document_name = v.document_name
);
GO

-- ============================================================
-- END OF DATABASE SCRIPT
-- ============================================================
