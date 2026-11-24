s-- ============================================================
-- E-ACCOUNTING WEBSITE DATABASE
-- MySQL 8.0+
-- Based on the 83-page E-Accounting UI / project definition.
--
-- IMPORTANT:
-- 1. Run this script in MySQL Workbench or the MySQL command line.
-- 2. This script creates the database and tables; it does not create
--    ASP.NET pages, C# models, controllers, or file-storage folders.
-- 3. Store password_hash only (never store plain-text passwords).
-- 4. Store uploaded file paths/URLs in the database; store the actual
--    files in your application's protected upload directory.
-- ============================================================

CREATE DATABASE IF NOT EXISTS e_accounting
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE e_accounting;

-- ============================================================
-- 1. USERS, AUTHENTICATION AND PROFESSIONAL / CLIENT PROFILES
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(190) NOT NULL UNIQUE,
    phone VARCHAR(20) NULL,
    password_hash VARCHAR(255) NOT NULL,
    user_type ENUM('CLIENT','CA','ADMIN') NOT NULL DEFAULT 'CLIENT',
    profile_photo_path VARCHAR(500) NULL,
    is_email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    account_status ENUM('PENDING','ACTIVE','SUSPENDED','INACTIVE') NOT NULL DEFAULT 'PENDING',
    last_login_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_type_status (user_type, account_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ca_profiles (
    ca_profile_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    qualification VARCHAR(255) NULL,
    professional_experience TEXT NULL,
    specialization VARCHAR(255) NULL,
    firm_name VARCHAR(180) NULL,
    firm_address TEXT NULL,
    membership_number VARCHAR(80) NULL,
    alternate_contact VARCHAR(20) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_ca_profiles_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS client_profiles (
    client_profile_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    date_of_birth DATE NULL,
    gender VARCHAR(30) NULL,
    contact_person VARCHAR(150) NULL,
    business_name VARCHAR(180) NULL,
    business_type VARCHAR(100) NULL,
    business_email VARCHAR(190) NULL,
    business_phone VARCHAR(20) NULL,
    gstin VARCHAR(20) NULL,
    pan_number VARCHAR(20) NULL,
    aadhaar_number VARCHAR(20) NULL,
    business_address TEXT NULL,
    city VARCHAR(100) NULL,
    state VARCHAR(100) NULL,
    postal_code VARCHAR(15) NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'India',
    bank_name VARCHAR(150) NULL,
    account_holder_name VARCHAR(150) NULL,
    account_number_encrypted VARCHAR(500) NULL,
    ifsc_code VARCHAR(20) NULL,
    bank_branch VARCHAR(150) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_client_profiles_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_client_business_name (business_name),
    INDEX idx_client_gstin (gstin)
) ENGINE=InnoDB;

-- A CA can manage multiple clients. A client can be assigned to a CA.
CREATE TABLE IF NOT EXISTS ca_clients (
    ca_client_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ca_user_id BIGINT UNSIGNED NOT NULL,
    client_user_id BIGINT UNSIGNED NOT NULL,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assignment_status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    notes TEXT NULL,
    CONSTRAINT uq_ca_client UNIQUE (ca_user_id, client_user_id),
    CONSTRAINT fk_ca_clients_ca FOREIGN KEY (ca_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ca_clients_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_ca_clients_client (client_user_id)
) ENGINE=InnoDB;

-- Email verification and one-time codes for client and CA registration/login.
CREATE TABLE IF NOT EXISTS verification_codes (
    verification_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    code_hash VARCHAR(255) NOT NULL,
    purpose ENUM('REGISTRATION','LOGIN','PASSWORD_RESET') NOT NULL,
    expires_at DATETIME NOT NULL,
    verified_at DATETIME NULL,
    attempts INT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_verification_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_verification_user_purpose (user_id, purpose, expires_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    reset_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    token_hash VARCHAR(255) NOT NULL,
    expires_at DATETIME NOT NULL,
    used_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reset_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_reset_user_expiry (user_id, expires_at)
) ENGINE=InnoDB;

-- ============================================================
-- 2. ACCOUNTING SERVICE CATALOGUE AND CLIENT SERVICE REQUESTS
-- ============================================================

CREATE TABLE IF NOT EXISTS service_categories (
    category_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(120) NOT NULL UNIQUE,
    description TEXT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS services (
    service_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id BIGINT UNSIGNED NOT NULL,
    service_code VARCHAR(40) NOT NULL UNIQUE,
    service_name VARCHAR(180) NOT NULL,
    description TEXT NULL,
    base_fee DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_services_category FOREIGN KEY (category_id)
        REFERENCES service_categories(category_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_services_category_active (category_id, is_active)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS service_requests (
    service_request_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    client_user_id BIGINT UNSIGNED NOT NULL,
    ca_user_id BIGINT UNSIGNED NULL,
    service_id BIGINT UNSIGNED NOT NULL,
    request_title VARCHAR(200) NULL,
    request_description TEXT NULL,
    financial_year VARCHAR(20) NULL,
    assessment_year VARCHAR(20) NULL,
    request_status ENUM('REQUESTED','DOCUMENTS_PENDING','UNDER_REVIEW','IN_PROGRESS','ON_HOLD','COMPLETED','REJECTED','CANCELLED')
        NOT NULL DEFAULT 'REQUESTED',
    requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    started_at DATETIME NULL,
    completed_at DATETIME NULL,
    remarks TEXT NULL,
    CONSTRAINT fk_service_req_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_service_req_ca FOREIGN KEY (ca_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_service_req_service FOREIGN KEY (service_id)
        REFERENCES services(service_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_service_req_client_status (client_user_id, request_status),
    INDEX idx_service_req_ca_status (ca_user_id, request_status),
    INDEX idx_service_req_service (service_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS service_status_history (
    history_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    service_request_id BIGINT UNSIGNED NOT NULL,
    changed_by_user_id BIGINT UNSIGNED NULL,
    old_status VARCHAR(40) NULL,
    new_status VARCHAR(40) NOT NULL,
    remarks TEXT NULL,
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_service_history_request FOREIGN KEY (service_request_id)
        REFERENCES service_requests(service_request_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_service_history_user FOREIGN KEY (changed_by_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_service_history_request_date (service_request_id, changed_at)
) ENGINE=InnoDB;

-- ============================================================
-- 3. DOCUMENTS, DOCUMENT REQUESTS, VERIFICATION AND SHARING
-- ============================================================

CREATE TABLE IF NOT EXISTS document_types (
    document_type_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    document_name VARCHAR(120) NOT NULL UNIQUE,
    description TEXT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS documents (
    document_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    client_user_id BIGINT UNSIGNED NOT NULL,
    uploaded_by_user_id BIGINT UNSIGNED NOT NULL,
    service_request_id BIGINT UNSIGNED NULL,
    document_type_id BIGINT UNSIGNED NULL,
    document_title VARCHAR(200) NOT NULL,
    original_file_name VARCHAR(255) NOT NULL,
    stored_file_path VARCHAR(600) NOT NULL,
    mime_type VARCHAR(120) NULL,
    file_size_bytes BIGINT UNSIGNED NULL,
    document_source ENUM('CLIENT_UPLOAD','CA_SHARED','SYSTEM') NOT NULL DEFAULT 'CLIENT_UPLOAD',
    document_status ENUM('PENDING','UNDER_REVIEW','VERIFIED','REJECTED','REQUESTED','ARCHIVED') NOT NULL DEFAULT 'PENDING',
    version_number INT UNSIGNED NOT NULL DEFAULT 1,
    uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    verified_by_user_id BIGINT UNSIGNED NULL,
    verified_at DATETIME NULL,
    verification_remarks TEXT NULL,
    CONSTRAINT fk_documents_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_documents_uploader FOREIGN KEY (uploaded_by_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_documents_service FOREIGN KEY (service_request_id)
        REFERENCES service_requests(service_request_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_documents_type FOREIGN KEY (document_type_id)
        REFERENCES document_types(document_type_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_documents_verifier FOREIGN KEY (verified_by_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_documents_client_status (client_user_id, document_status),
    INDEX idx_documents_service (service_request_id),
    INDEX idx_documents_uploaded_at (uploaded_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS document_requests (
    document_request_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    client_user_id BIGINT UNSIGNED NOT NULL,
    ca_user_id BIGINT UNSIGNED NOT NULL,
    service_request_id BIGINT UNSIGNED NULL,
    document_type_id BIGINT UNSIGNED NULL,
    requested_document_name VARCHAR(180) NOT NULL,
    purpose_description TEXT NULL,
    request_status ENUM('REQUESTED','SUBMITTED','ACCEPTED','REJECTED','CANCELLED') NOT NULL DEFAULT 'REQUESTED',
    requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_date DATE NULL,
    fulfilled_document_id BIGINT UNSIGNED NULL,
    CONSTRAINT fk_doc_req_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_doc_req_ca FOREIGN KEY (ca_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_doc_req_service FOREIGN KEY (service_request_id)
        REFERENCES service_requests(service_request_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_doc_req_type FOREIGN KEY (document_type_id)
        REFERENCES document_types(document_type_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_doc_req_fulfilled FOREIGN KEY (fulfilled_document_id)
        REFERENCES documents(document_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_doc_req_client_status (client_user_id, request_status),
    INDEX idx_doc_req_ca_status (ca_user_id, request_status)
) ENGINE=InnoDB;

-- ============================================================
-- 4. SUPPORT TICKETS AND TICKET STATUS HISTORY
-- ============================================================

CREATE TABLE IF NOT EXISTS tickets (
    ticket_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ticket_number VARCHAR(40) NOT NULL UNIQUE,
    client_user_id BIGINT UNSIGNED NOT NULL,
    raised_by_user_id BIGINT UNSIGNED NOT NULL,
    assigned_ca_user_id BIGINT UNSIGNED NULL,
    subject VARCHAR(200) NOT NULL,
    category ENUM('TAX','PAYROLL','BILLING','ACCOUNT','TECHNICAL','OTHER') NOT NULL DEFAULT 'OTHER',
    description TEXT NOT NULL,
    priority ENUM('LOW','MEDIUM','HIGH','URGENT') NOT NULL DEFAULT 'MEDIUM',
    ticket_status ENUM('OPEN','IN_PROGRESS','WAITING_FOR_CLIENT','RESOLVED','CLOSED','REJECTED') NOT NULL DEFAULT 'OPEN',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    resolved_at DATETIME NULL,
    CONSTRAINT fk_tickets_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tickets_raiser FOREIGN KEY (raised_by_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tickets_ca FOREIGN KEY (assigned_ca_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_tickets_client_status (client_user_id, ticket_status),
    INDEX idx_tickets_ca_status (assigned_ca_user_id, ticket_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ticket_status_history (
    ticket_history_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ticket_id BIGINT UNSIGNED NOT NULL,
    changed_by_user_id BIGINT UNSIGNED NULL,
    old_status VARCHAR(40) NULL,
    new_status VARCHAR(40) NOT NULL,
    comment TEXT NULL,
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ticket_history_ticket FOREIGN KEY (ticket_id)
        REFERENCES tickets(ticket_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_history_user FOREIGN KEY (changed_by_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_ticket_history_ticket_date (ticket_id, changed_at)
) ENGINE=InnoDB;

-- ============================================================
-- 5. APPOINTMENTS AND CALENDAR EVENTS
-- ============================================================

CREATE TABLE IF NOT EXISTS appointments (
    appointment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    client_user_id BIGINT UNSIGNED NOT NULL,
    ca_user_id BIGINT UNSIGNED NULL,
    service_id BIGINT UNSIGNED NULL,
    appointment_type VARCHAR(120) NOT NULL,
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NULL,
    reason TEXT NULL,
    meeting_mode ENUM('IN_PERSON','ONLINE','PHONE') NOT NULL DEFAULT 'ONLINE',
    meeting_link VARCHAR(500) NULL,
    appointment_status ENUM('REQUESTED','UPCOMING','CONFIRMED','RESCHEDULED','REJECTED','COMPLETED','CANCELLED') NOT NULL DEFAULT 'REQUESTED',
    ca_remarks TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_appointments_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_appointments_ca FOREIGN KEY (ca_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_appointments_service FOREIGN KEY (service_id)
        REFERENCES services(service_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_appointments_client_date (client_user_id, appointment_date),
    INDEX idx_appointments_ca_date (ca_user_id, appointment_date),
    INDEX idx_appointments_status (appointment_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS calendar_events (
    event_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    owner_user_id BIGINT UNSIGNED NOT NULL,
    client_user_id BIGINT UNSIGNED NULL,
    service_request_id BIGINT UNSIGNED NULL,
    event_title VARCHAR(200) NOT NULL,
    event_type ENUM('GST_DUE_DATE','TAX_DUE_DATE','PAYMENT_DUE_DATE','PAYROLL','AUDIT_REVIEW','APPOINTMENT','OTHER') NOT NULL DEFAULT 'OTHER',
    event_description TEXT NULL,
    start_datetime DATETIME NOT NULL,
    end_datetime DATETIME NULL,
    reminder_at DATETIME NULL,
    event_status ENUM('SCHEDULED','COMPLETED','CANCELLED') NOT NULL DEFAULT 'SCHEDULED',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_events_owner FOREIGN KEY (owner_user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_events_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_events_service FOREIGN KEY (service_request_id)
        REFERENCES service_requests(service_request_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_events_owner_datetime (owner_user_id, start_datetime),
    INDEX idx_events_client_datetime (client_user_id, start_datetime)
) ENGINE=InnoDB;

-- ============================================================
-- 6. PAYMENTS
-- ============================================================

CREATE TABLE IF NOT EXISTS payments (
    payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    client_user_id BIGINT UNSIGNED NOT NULL,
    ca_user_id BIGINT UNSIGNED NULL,
    service_request_id BIGINT UNSIGNED NULL,
    payment_number VARCHAR(50) NOT NULL UNIQUE,
    transaction_id VARCHAR(150) NULL,
    payment_method ENUM('CASH','UPI','CARD','NET_BANKING','BANK_TRANSFER','OTHER') NOT NULL DEFAULT 'OTHER',
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(12,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    payment_status ENUM('PENDING','PROCESSING','COMPLETED','FAILED','REFUNDED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    payment_date DATETIME NULL,
    remarks TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payments_client FOREIGN KEY (client_user_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_payments_ca FOREIGN KEY (ca_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_payments_service_req FOREIGN KEY (service_request_id)
        REFERENCES service_requests(service_request_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_payments_client_status (client_user_id, payment_status),
    INDEX idx_payments_date (payment_date),
    INDEX idx_payments_transaction (transaction_id)
) ENGINE=InnoDB;

-- ============================================================
-- 7. NOTIFICATIONS AND USER NOTIFICATION PREFERENCES
-- ============================================================

CREATE TABLE IF NOT EXISTS notifications (
    notification_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    created_by_user_id BIGINT UNSIGNED NULL,
    notification_title VARCHAR(200) NOT NULL,
    notification_message TEXT NOT NULL,
    notification_type ENUM('DOCUMENT','TICKET','APPOINTMENT','PAYMENT','SERVICE','GENERAL','SYSTEM') NOT NULL DEFAULT 'GENERAL',
    target_audience ENUM('ALL_CLIENTS','SELECTED_CLIENTS','ALL_CA','INDIVIDUAL_USER') NOT NULL DEFAULT 'INDIVIDUAL_USER',
    scheduled_at DATETIME NULL,
    sent_at DATETIME NULL,
    notification_status ENUM('DRAFT','SCHEDULED','SENT','CANCELLED') NOT NULL DEFAULT 'DRAFT',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notifications_creator FOREIGN KEY (created_by_user_id)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_notifications_schedule_status (scheduled_at, notification_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notification_recipients (
    recipient_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    notification_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    delivered_at DATETIME NULL,
    read_at DATETIME NULL,
    delivery_status ENUM('PENDING','DELIVERED','FAILED') NOT NULL DEFAULT 'PENDING',
    CONSTRAINT uq_notification_recipient UNIQUE (notification_id, user_id),
    CONSTRAINT fk_recipient_notification FOREIGN KEY (notification_id)
        REFERENCES notifications(notification_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_recipient_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_recipient_user_read (user_id, read_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notification_settings (
    setting_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    document_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    ticket_updates BOOLEAN NOT NULL DEFAULT TRUE,
    appointment_reminders BOOLEAN NOT NULL DEFAULT TRUE,
    payment_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    service_updates BOOLEAN NOT NULL DEFAULT TRUE,
    email_notifications BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_notification_settings_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 8. FEEDBACK, RATINGS AND INFORMATION / HELP CONTENT
-- ============================================================

CREATE TABLE IF NOT EXISTS feedback (
    feedback_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    feedback_category ENUM('SUGGESTION','BUG_REPORT','SERVICE','SUPPORT','GENERAL','OTHER') NOT NULL DEFAULT 'GENERAL',
    subject VARCHAR(200) NULL,
    comments TEXT NOT NULL,
    feedback_status ENUM('SUBMITTED','UNDER_REVIEW','RESPONDED','CLOSED') NOT NULL DEFAULT 'SUBMITTED',
    submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_feedback_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_feedback_status_date (feedback_status, submitted_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ratings (
    rating_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    rating TINYINT UNSIGNED NOT NULL,
    comments TEXT NULL,
    rated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_rating_range CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_ratings_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_ratings_date (rated_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS help_articles (
    article_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    audience ENUM('CLIENT','CA','BOTH') NOT NULL DEFAULT 'BOTH',
    content_type ENUM('FAQ','USER_GUIDE','CONTACT','ABOUT','TERMS','PRIVACY') NOT NULL,
    title VARCHAR(220) NOT NULL,
    content LONGTEXT NULL,
    display_order INT NOT NULL DEFAULT 0,
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_help_audience_type (audience, content_type, is_published)
) ENGINE=InnoDB;

-- ============================================================
-- 9. INITIAL LOOKUP DATA
-- ============================================================

INSERT IGNORE INTO service_categories (category_name, description) VALUES
('PAN Card', 'PAN card related services'),
('MSME Registration', 'MSME registration services'),
('Account Management', 'Accounting and account management services'),
('Income Tax Return', 'Income Tax Return filing services'),
('GST Return', 'GST return filing services'),
('TDS Return', 'Tax Deducted at Source return filing and correction'),
('TCS Return', 'Tax Collected at Source return filing and compliance');

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'PAN-NEW', 'PAN Card Application', 'PAN card application service', 0.00
FROM service_categories WHERE category_name = 'PAN Card';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'MSME-REG', 'MSME Registration', 'MSME registration service', 0.00
FROM service_categories WHERE category_name = 'MSME Registration';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'ACC-MGMT', 'Account Management', 'Professional account management service', 0.00
FROM service_categories WHERE category_name = 'Account Management';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'ITR-1', 'ITR-1 Filing', 'Income Tax Return filing option ITR-1', 0.00
FROM service_categories WHERE category_name = 'Income Tax Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'ITR-2', 'ITR-2 Filing', 'Income Tax Return filing option ITR-2', 0.00
FROM service_categories WHERE category_name = 'Income Tax Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'ITR-3', 'ITR-3 Filing', 'Income Tax Return filing option ITR-3', 0.00
FROM service_categories WHERE category_name = 'Income Tax Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'ITR-4', 'ITR-4 Filing', 'Income Tax Return filing option ITR-4', 0.00
FROM service_categories WHERE category_name = 'Income Tax Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'ITR-5', 'ITR-5 Filing', 'Income Tax Return filing option ITR-5', 0.00
FROM service_categories WHERE category_name = 'Income Tax Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'ITR-6', 'ITR-6 Filing', 'Income Tax Return filing option ITR-6', 0.00
FROM service_categories WHERE category_name = 'Income Tax Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'GSTR-1', 'GSTR-1 Filing', 'GST outward supplies return', 0.00
FROM service_categories WHERE category_name = 'GST Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'GSTR-3B', 'GSTR-3B Filing', 'GST summary return', 0.00
FROM service_categories WHERE category_name = 'GST Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'GSTR-9', 'GSTR-9 Filing', 'Annual GST return', 0.00
FROM service_categories WHERE category_name = 'GST Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'TDS-RETURN', 'TDS Return Filing', 'TDS return filing and correction service', 0.00
FROM service_categories WHERE category_name = 'TDS Return';

INSERT IGNORE INTO services (category_id, service_code, service_name, description, base_fee)
SELECT category_id, 'TCS-RETURN', 'TCS Return Filing', 'TCS return filing and compliance service', 0.00
FROM service_categories WHERE category_name = 'TCS Return';

INSERT IGNORE INTO document_types (document_name, description) VALUES
('Aadhaar Card', 'Aadhaar identity document'),
('PAN Card', 'PAN identity document'),
('GST Filing Sheet', 'GST filing related document'),
('Income Tax Filing Sheet', 'Income Tax filing related document'),
('Bank Statement', 'Bank account statement'),
('Business Registration', 'Business registration proof'),
('Other', 'Other supporting document');

-- ============================================================
-- END OF DATABASE SCRIPT
-- ============================================================
