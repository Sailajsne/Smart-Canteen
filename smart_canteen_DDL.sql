DROP DATABASE IF EXISTS smart_canteen;
CREATE DATABASE smart_canteen;
USE smart_canteen;

CREATE TABLE user (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone_number VARCHAR(15),
    verification_status BOOLEAN DEFAULT FALSE,
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    reward_points INT DEFAULT 0,
    balance DECIMAL(12,2) DEFAULT 0
);

CREATE TABLE merchant (
    merchant_id INT AUTO_INCREMENT PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    location VARCHAR(255),
    operating_hours VARCHAR(50),
    average_rating DECIMAL(2,1),
    total_review INT DEFAULT 0,
    badge_top_merchant BOOLEAN DEFAULT FALSE,
    priority_appearance BOOLEAN DEFAULT FALSE,
    sanction_status VARCHAR(20),
    last_evaluation_date DATE
);

CREATE TABLE cashier (
    cashier_id INT PRIMARY KEY,
    cashier_name VARCHAR(100) NOT NULL,
    pin_access VARCHAR(10) NOT NULL
);

CREATE TABLE menu (
    menu_id INT AUTO_INCREMENT PRIMARY KEY,
    merchant_id INT NOT NULL,
    menu_name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(50),
    stock INT DEFAULT 0,
    last_stock_update DATETIME,
    is_menu_special BOOLEAN DEFAULT FALSE,
    special_application_date DATETIME,

    FOREIGN KEY (merchant_id)
        REFERENCES merchant(merchant_id)
);

CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_platform VARCHAR(20),
	 grand_total DECIMAL(12,2) NOT NULL,
    admin_fee DECIMAL(10,2) DEFAULT 0,
    transaction_status VARCHAR(20),
    transaction_time DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES user(user_id)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL,
    merchant_id INT NOT NULL,
    cashier_id INT,
    order_type ENUM('langsung','pre-order'),
    
    pickup_time DATETIME,
    confirmation_time DATETIME,
    queue_number INT,
    order_status VARCHAR(20),
    delivery_method VARCHAR(20),
    
    delivery_fee DECIMAL(10,2),
    total_price DECIMAL(12,2),
    cancellation_reason TEXT,
    resolution_type ENUM('refund','substitusi'),

    FOREIGN KEY (transaction_id)
    REFERENCES transactions(transaction_id),

    FOREIGN KEY (merchant_id)
    REFERENCES merchant(merchant_id),

    FOREIGN KEY (cashier_id)
    REFERENCES cashier(cashier_id)
);

CREATE TABLE order_detail (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    menu_id INT NOT NULL,
    quantity INT NOT NULL,
	 unit_price DECIMAL(10,2) NOT NULL,
	 subtotal DECIMAL(12,2) NOT NULL,

    status_item ENUM(
        'tersedia',
        'habis',
        'substitusi'
    ),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY (menu_id)
    REFERENCES menu(menu_id)
);

CREATE TABLE payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL UNIQUE,
    payment_method ENUM(
        'saldo kantin',
        'OVO',
        'GoPay',
        'Dana',
        'ShopeePay',
        'kartu debit kampus'
    ) NOT NULL,

    total_payment DECIMAL(12,2) NOT NULL,
    cashback_earned DECIMAL(12,2) DEFAULT 0,
    payment_status VARCHAR(20),
    payment_time DATETIME,

    FOREIGN KEY (transaction_id)
    REFERENCES transactions(transaction_id)
);

CREATE TABLE topup (
    topup_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    topup_method ENUM(
        'aplikasi',
        'minimarket kampus',
        'transfer bank'
    ) NOT NULL,

    amount DECIMAL(12,2) NOT NULL,
    topup_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    topup_status VARCHAR(20),

    FOREIGN KEY (user_id)
    REFERENCES user(user_id)
);

CREATE TABLE voucher (
    voucher_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    voucher_type ENUM('diskon','makanan') NOT NULL,
	 voucher_value DECIMAL(10,2) NOT NULL,
    expired_date DATE,
    voucher_status VARCHAR(20),

    FOREIGN KEY (user_id)
    REFERENCES user(user_id)
);

CREATE TABLE promo (
    promo_id INT AUTO_INCREMENT PRIMARY KEY,
    merchant_id INT,
    promo_type ENUM('volume', 'waktu'),
    volume_limit INT,
    time_start TIME,
    end_time TIME,
    date_start DATE,
    end_date DATE,
    discount_value DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (merchant_id)
    REFERENCES merchant(merchant_id)
);

CREATE TABLE review (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    merchant_id INT NOT NULL,
    order_id INT NOT NULL UNIQUE,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    review_time DATETIME,

    FOREIGN KEY (user_id)
    REFERENCES user(user_id),

    FOREIGN KEY (merchant_id)
    REFERENCES merchant(merchant_id),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);