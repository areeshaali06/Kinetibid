USE AuctionDB;
GO

-- =============================================
-- DROP EXISTING OBJECTS (clean slate)
-- =============================================
IF OBJECT_ID('trg_PreventSelfBid',     'TR') IS NOT NULL DROP TRIGGER trg_PreventSelfBid;
IF OBJECT_ID('trg_UpdateCurrentPrice', 'TR') IS NOT NULL DROP TRIGGER trg_UpdateCurrentPrice;
IF OBJECT_ID('trg_PreventBidAfterEnd', 'TR') IS NOT NULL DROP TRIGGER trg_PreventBidAfterEnd;
IF OBJECT_ID('trg_AuditUserDelete',    'TR') IS NOT NULL DROP TRIGGER trg_AuditUserDelete;
IF OBJECT_ID('trg_LogAuctionCreate',   'TR') IS NOT NULL DROP TRIGGER trg_LogAuctionCreate;

IF OBJECT_ID('PlaceBid',                    'P') IS NOT NULL DROP PROCEDURE PlaceBid;
IF OBJECT_ID('sp_CreateAuction',            'P') IS NOT NULL DROP PROCEDURE sp_CreateAuction;
IF OBJECT_ID('sp_DeleteAuction',            'P') IS NOT NULL DROP PROCEDURE sp_DeleteAuction;
IF OBJECT_ID('sp_DeleteUser',               'P') IS NOT NULL DROP PROCEDURE sp_DeleteUser;
IF OBJECT_ID('sp_RegisterUser',             'P') IS NOT NULL DROP PROCEDURE sp_RegisterUser;
IF OBJECT_ID('sp_UpdateProfile',            'P') IS NOT NULL DROP PROCEDURE sp_UpdateProfile;
IF OBJECT_ID('sp_GetDashboard',             'P') IS NOT NULL DROP PROCEDURE sp_GetDashboard;
IF OBJECT_ID('sp_GetMyAuctions',            'P') IS NOT NULL DROP PROCEDURE sp_GetMyAuctions;
IF OBJECT_ID('sp_GetMyBids',                'P') IS NOT NULL DROP PROCEDURE sp_GetMyBids;
IF OBJECT_ID('sp_GetAuctionDetail',         'P') IS NOT NULL DROP PROCEDURE sp_GetAuctionDetail;
IF OBJECT_ID('sp_GetBidHistory',            'P') IS NOT NULL DROP PROCEDURE sp_GetBidHistory;
IF OBJECT_ID('sp_GetAuctionStats',          'P') IS NOT NULL DROP PROCEDURE sp_GetAuctionStats;
IF OBJECT_ID('sp_GetCategoryReport',        'P') IS NOT NULL DROP PROCEDURE sp_GetCategoryReport;
IF OBJECT_ID('sp_GetPendingAuctions',       'P') IS NOT NULL DROP PROCEDURE sp_GetPendingAuctions;
IF OBJECT_ID('sp_ReviewAuction',            'P') IS NOT NULL DROP PROCEDURE sp_ReviewAuction;
IF OBJECT_ID('sp_RequestAdminRole',         'P') IS NOT NULL DROP PROCEDURE sp_RequestAdminRole;
IF OBJECT_ID('sp_ReviewAdminRequest',       'P') IS NOT NULL DROP PROCEDURE sp_ReviewAdminRequest;
IF OBJECT_ID('sp_GetPendingAdminRequests',  'P') IS NOT NULL DROP PROCEDURE sp_GetPendingAdminRequests;

IF OBJECT_ID('vw_AuctionDetails',  'V') IS NOT NULL DROP VIEW vw_AuctionDetails;
IF OBJECT_ID('vw_BidLeaderboard',  'V') IS NOT NULL DROP VIEW vw_BidLeaderboard;
IF OBJECT_ID('vw_UserStats',       'V') IS NOT NULL DROP VIEW vw_UserStats;

IF OBJECT_ID('Bids',          'U') IS NOT NULL DROP TABLE Bids;
IF OBJECT_ID('Auctions',      'U') IS NOT NULL DROP TABLE Auctions;
IF OBJECT_ID('Items',         'U') IS NOT NULL DROP TABLE Items;
IF OBJECT_ID('AdminRequests', 'U') IS NOT NULL DROP TABLE AdminRequests;
IF OBJECT_ID('AuditLog',      'U') IS NOT NULL DROP TABLE AuditLog;
IF OBJECT_ID('Users',         'U') IS NOT NULL DROP TABLE Users;
GO

-- =============================================
-- DDL: CREATE TABLES
-- =============================================

CREATE TABLE Users (
    user_id       INT           PRIMARY KEY IDENTITY(1,1),
    name          VARCHAR(100)  NOT NULL,
    email         VARCHAR(100)  NOT NULL UNIQUE,
    password      VARCHAR(255)  NOT NULL,
    phone         VARCHAR(20)   DEFAULT '',
    role          VARCHAR(20)   DEFAULT 'user'
                                CHECK (role IN ('user', 'admin')),
    is_active     BIT           DEFAULT 1,
    created_at    DATETIME      DEFAULT GETDATE(),
    CONSTRAINT chk_email CHECK (email LIKE '%@%.%')
);

CREATE TABLE AuditLog (
    log_id        INT           PRIMARY KEY IDENTITY(1,1),
    action        VARCHAR(100)  NOT NULL,
    table_name    VARCHAR(50)   NOT NULL,
    record_id     INT,
    performed_by  INT,
    performed_at  DATETIME      DEFAULT GETDATE(),
    details       VARCHAR(500)
);

CREATE TABLE Items (
    item_id        INT            PRIMARY KEY IDENTITY(1,1),
    title          VARCHAR(100)   NOT NULL,
    description    VARCHAR(500)   DEFAULT '',
    starting_price DECIMAL(10,2)  NOT NULL
                                  CHECK (starting_price > 0),
    seller_id      INT            NOT NULL
                                  FOREIGN KEY REFERENCES Users(user_id),
    category       VARCHAR(50)    DEFAULT 'General'
                                  CHECK (category IN (
                                      'Electronics','Clothing','Books',
                                      'Furniture','Vehicles','General')),
    image_data     VARBINARY(MAX) NULL,
    image_type     VARCHAR(50)    NULL,
    created_at     DATETIME       DEFAULT GETDATE()
);

CREATE TABLE Auctions (
    auction_id    INT           PRIMARY KEY IDENTITY(1,1),
    item_id       INT           NOT NULL UNIQUE
                                FOREIGN KEY REFERENCES Items(item_id),
    end_time      DATETIME      NOT NULL,
    current_price DECIMAL(10,2) NOT NULL
                                CHECK (current_price >= 0),
    min_increment DECIMAL(10,2) NOT NULL DEFAULT 1.00
                                CHECK (min_increment > 0),
    is_approved   BIT           NOT NULL DEFAULT 0,
    is_deleted    BIT           DEFAULT 0,
    created_at    DATETIME      DEFAULT GETDATE(),
    CONSTRAINT chk_endtime CHECK (end_time > created_at)
);

CREATE TABLE Bids (
    bid_id        INT           PRIMARY KEY IDENTITY(1,1),
    auction_id    INT           NOT NULL
                                FOREIGN KEY REFERENCES Auctions(auction_id),
    user_id       INT           NOT NULL
                                FOREIGN KEY REFERENCES Users(user_id),
    bid_amount    DECIMAL(10,2) NOT NULL
                                CHECK (bid_amount > 0),
    bid_time      DATETIME      DEFAULT GETDATE()
);

CREATE TABLE AdminRequests (
    request_id    INT          PRIMARY KEY IDENTITY(1,1),
    user_id       INT          NOT NULL FOREIGN KEY REFERENCES Users(user_id),
    requested_at  DATETIME     DEFAULT GETDATE(),
    updated_at    DATETIME     DEFAULT GETDATE() NOT NULL,
    status        VARCHAR(20)  DEFAULT 'pending'
                               CHECK (status IN ('pending', 'approved', 'rejected')),
    request_count INT          DEFAULT 1 NOT NULL,
    reviewed_by   INT          NULL FOREIGN KEY REFERENCES Users(user_id),
    reviewed_at   DATETIME     NULL
);
GO

-- =============================================
-- VIEWS
-- =============================================

CREATE VIEW vw_AuctionDetails AS
SELECT
    a.auction_id,
    a.end_time,
    a.current_price,
    a.min_increment,
    a.is_deleted,
    a.is_approved,
    a.created_at,
    i.title,
    i.description,
    i.starting_price,
    i.category,
    i.seller_id,
    i.image_data,
    i.image_type,
    u.name          AS seller_name,
    u.email         AS seller_email,
    CASE
        WHEN a.is_deleted  = 1       THEN 'Deleted'
        WHEN a.is_approved = 0       THEN 'Pending Approval'
        WHEN a.end_time > GETDATE()  THEN 'Active'
        ELSE                              'Closed'
    END             AS status,
    (SELECT COUNT(*)
     FROM Bids b
     WHERE b.auction_id = a.auction_id)                           AS total_bids,
    (SELECT TOP 1 b.user_id
     FROM Bids b
     WHERE b.auction_id = a.auction_id
     ORDER BY b.bid_amount DESC)                                  AS winner_id,
    (SELECT TOP 1 u2.name
     FROM Bids b
     JOIN Users u2 ON b.user_id = u2.user_id
     WHERE b.auction_id = a.auction_id
     ORDER BY b.bid_amount DESC)                                  AS winner_name,
    (SELECT TOP 1 b.bid_amount
     FROM Bids b
     WHERE b.auction_id = a.auction_id
     ORDER BY b.bid_amount DESC)                                  AS winning_bid
FROM Auctions a
JOIN Items    i ON a.item_id   = i.item_id
JOIN Users    u ON i.seller_id = u.user_id;
GO

CREATE VIEW vw_BidLeaderboard AS
SELECT
    u.name,
    COUNT(DISTINCT b.auction_id)  AS auctions_participated,
    COUNT(b.bid_id)               AS total_bids_placed,
    MAX(b.bid_amount)             AS highest_bid_ever,
    SUM(b.bid_amount)             AS total_amount_bid,
    AVG(b.bid_amount)             AS avg_bid_amount
FROM Bids b
JOIN Users u ON b.user_id = u.user_id
GROUP BY u.user_id, u.name;
GO

CREATE VIEW vw_UserStats AS
SELECT
    u.user_id,
    u.name,
    u.email,
    u.created_at,
    (SELECT COUNT(*) FROM Items i WHERE i.seller_id = u.user_id)       AS auctions_hosted,
    (SELECT COUNT(DISTINCT b.auction_id)
     FROM Bids b WHERE b.user_id = u.user_id)                          AS auctions_bid_on,
    (SELECT COUNT(*)
     FROM Bids b
     JOIN Auctions a ON b.auction_id = a.auction_id
     WHERE b.user_id = u.user_id
       AND a.end_time <= GETDATE()
       AND b.bid_amount = (
           SELECT MAX(b2.bid_amount)
           FROM Bids b2
           WHERE b2.auction_id = a.auction_id))                        AS auctions_won
FROM Users u
WHERE u.is_active = 1;
GO

-- =============================================
-- TRIGGERS
-- =============================================

-- Trigger 1: Prevent self-bidding and bidding on closed/deleted auctions
CREATE TRIGGER trg_PreventSelfBid
ON Bids
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted ins
        JOIN Auctions a ON ins.auction_id = a.auction_id
        JOIN Items    i ON a.item_id      = i.item_id
        WHERE i.seller_id = ins.user_id
    )
    BEGIN
        RAISERROR('You cannot bid on your own auction.', 16, 1);
        RETURN;
    END

    IF EXISTS (
        SELECT 1
        FROM inserted ins
        JOIN Auctions a ON ins.auction_id = a.auction_id
        WHERE a.end_time <= GETDATE() OR a.is_deleted = 1
    )
    BEGIN
        RAISERROR('Auction has ended or been deleted.', 16, 1);
        RETURN;
    END

    INSERT INTO Bids (auction_id, user_id, bid_amount, bid_time)
    SELECT auction_id, user_id, bid_amount, bid_time FROM inserted;
END;
GO

-- Trigger 2: Auto-update current_price when a bid is placed
CREATE TRIGGER trg_UpdateCurrentPrice
ON Bids
AFTER INSERT
AS
BEGIN
    UPDATE Auctions
    SET current_price = ins.bid_amount
    FROM Auctions a
    JOIN inserted ins ON a.auction_id = ins.auction_id
    WHERE ins.bid_amount > a.current_price;
END;
GO

-- Trigger 3: Audit log on user deactivation
CREATE TRIGGER trg_AuditUserDelete
ON Users
AFTER UPDATE
AS
BEGIN
    IF UPDATE(is_active)
    BEGIN
        INSERT INTO AuditLog (action, table_name, record_id, details)
        SELECT 'USER_DEACTIVATED', 'Users', user_id,
               'User ' + name + ' deactivated at ' + CONVERT(VARCHAR, GETDATE(), 120)
        FROM inserted
        WHERE is_active = 0;
    END
END;
GO

-- Trigger 4: Audit log when auction is created
CREATE TRIGGER trg_LogAuctionCreate
ON Auctions
AFTER INSERT
AS
BEGIN
    INSERT INTO AuditLog (action, table_name, record_id, details)
    SELECT 'AUCTION_CREATED', 'Auctions', auction_id,
           'Auction ID ' + CAST(auction_id AS VARCHAR) +
           ' created at ' + CONVERT(VARCHAR, GETDATE(), 120)
    FROM inserted;
END;
GO

-- =============================================
-- STORED PROCEDURES
-- =============================================

-- SP 1: Register user
CREATE PROCEDURE sp_RegisterUser
    @name     VARCHAR(100),
    @email    VARCHAR(100),
    @password VARCHAR(255),
    @phone    VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Users WHERE email = @email)
    BEGIN
        RAISERROR('Email already registered.', 16, 1);
        RETURN;
    END
    INSERT INTO Users (name, email, password, phone)
    VALUES (@name, @email, @password, @phone);
    SELECT SCOPE_IDENTITY() AS new_user_id;
END;
GO

-- SP 2: Update profile
CREATE PROCEDURE sp_UpdateProfile
    @user_id     INT,
    @name        VARCHAR(100),
    @email       VARCHAR(100),
    @phone       VARCHAR(20),
    @newpassword VARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Users
    SET name  = @name,
        email = @email,
        phone = @phone
    WHERE user_id = @user_id;

    IF @newpassword IS NOT NULL
        UPDATE Users SET password = @newpassword WHERE user_id = @user_id;

    INSERT INTO AuditLog (action, table_name, record_id, details)
    VALUES ('PROFILE_UPDATED', 'Users', @user_id,
            'Profile updated at ' + CONVERT(VARCHAR, GETDATE(), 120));
END;
GO

-- SP 3: Deactivate (soft-delete) user
CREATE PROCEDURE sp_DeleteUser
    @user_id INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM Bids b
        JOIN Auctions a ON b.auction_id = a.auction_id
        WHERE b.user_id  = @user_id
          AND a.end_time > GETDATE()
          AND a.is_deleted = 0
    )
    BEGIN
        RAISERROR('Cannot delete account while you have active bids.', 16, 1);
        RETURN;
    END
    IF EXISTS (
        SELECT 1
        FROM Items i
        JOIN Auctions a ON i.item_id = a.item_id
        WHERE i.seller_id = @user_id
          AND a.end_time  > GETDATE()
          AND a.is_deleted = 0
    )
    BEGIN
        RAISERROR('Cannot delete account while you have active auctions running.', 16, 1);
        RETURN;
    END
    UPDATE Users SET is_active = 0 WHERE user_id = @user_id;
END;
GO

-- SP 4: Create auction (with optional image)
CREATE PROCEDURE sp_CreateAuction
    @title          VARCHAR(100),
    @description    VARCHAR(500),
    @starting_price DECIMAL(10,2),
    @seller_id      INT,
    @category       VARCHAR(50),
    @end_time       DATETIME,
    @min_increment  DECIMAL(10,2),
    @image_data     VARBINARY(MAX) = NULL,
    @image_type     VARCHAR(50)    = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @starting_price <= 0
        BEGIN RAISERROR('Starting price must be greater than 0.', 16, 1); RETURN; END
    IF @end_time <= GETDATE()
        BEGIN RAISERROR('End time must be in the future.', 16, 1); RETURN; END
    IF @min_increment <= 0
        BEGIN RAISERROR('Minimum increment must be greater than 0.', 16, 1); RETURN; END

    DECLARE @item_id INT;
    INSERT INTO Items (title, description, starting_price, seller_id, category, image_data, image_type)
    VALUES (@title, @description, @starting_price, @seller_id, @category, @image_data, @image_type);
    SET @item_id = SCOPE_IDENTITY();

    INSERT INTO Auctions (item_id, end_time, current_price, min_increment)
    VALUES (@item_id, @end_time, @starting_price, @min_increment);

    SELECT SCOPE_IDENTITY() AS new_auction_id;
END;
GO

-- SP 5: Delete auction (soft-delete, only if no bids)
CREATE PROCEDURE sp_DeleteAuction
    @auction_id INT,
    @user_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (
        SELECT 1
        FROM Auctions a
        JOIN Items i ON a.item_id = i.item_id
        WHERE a.auction_id = @auction_id
          AND i.seller_id  = @user_id
    )
    BEGIN
        RAISERROR('You do not own this auction.', 16, 1); RETURN;
    END
    IF EXISTS (SELECT 1 FROM Bids WHERE auction_id = @auction_id)
    BEGIN
        RAISERROR('Cannot delete auction that already has bids.', 16, 1); RETURN;
    END
    UPDATE Auctions SET is_deleted = 1 WHERE auction_id = @auction_id;

    INSERT INTO AuditLog (action, table_name, record_id, performed_by, details)
    VALUES ('AUCTION_DELETED', 'Auctions', @auction_id, @user_id,
            'Auction soft-deleted at ' + CONVERT(VARCHAR, GETDATE(), 120));
END;
GO

-- SP 6: Place bid
CREATE PROCEDURE PlaceBid
    @auction_id INT,
    @user_id    INT,
    @bid_amount DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @current_price DECIMAL(10,2);
    DECLARE @min_increment DECIMAL(10,2);
    DECLARE @end_time      DATETIME;
    DECLARE @is_deleted    BIT;
    DECLARE @is_approved   BIT;
    DECLARE @seller_id     INT;
    DECLARE @top_bidder_id INT;

    SELECT
        @current_price = a.current_price,
        @min_increment = a.min_increment,
        @end_time      = a.end_time,
        @is_deleted    = a.is_deleted,
        @is_approved   = a.is_approved,
        @seller_id     = i.seller_id
    FROM Auctions a
    JOIN Items i ON a.item_id = i.item_id
    WHERE a.auction_id = @auction_id;

    IF @is_deleted = 1
        BEGIN RAISERROR('This auction has been deleted.', 16, 1); RETURN; END
    IF @is_approved = 0
        BEGIN RAISERROR('This auction is not yet approved.', 16, 1); RETURN; END
    IF @end_time <= GETDATE()
        BEGIN RAISERROR('This auction has already ended.', 16, 1); RETURN; END
    IF @seller_id = @user_id
        BEGIN RAISERROR('You cannot bid on your own auction.', 16, 1); RETURN; END

    -- Prevent consecutive bids by the same user
    SELECT TOP 1 @top_bidder_id = user_id
    FROM Bids
    WHERE auction_id = @auction_id
    ORDER BY bid_amount DESC;

    IF @top_bidder_id = @user_id
        BEGIN RAISERROR('You are already the highest bidder. Wait for someone else to bid first.', 16, 1); RETURN; END

    IF @bid_amount < (@current_price + @min_increment)
        BEGIN
            DECLARE @min_required VARCHAR(50);
            SET @min_required = CAST(@current_price + @min_increment AS VARCHAR);
            RAISERROR('Bid too low. Minimum required bid is %s.', 16, 1, @min_required);
            RETURN;
        END

    INSERT INTO Bids (auction_id, user_id, bid_amount)
    VALUES (@auction_id, @user_id, @bid_amount);
END;
GO

-- SP 7: Get dashboard auctions (approved only, with filter support)
CREATE PROCEDURE sp_GetDashboard
    @category VARCHAR(50) = NULL,
    @status   VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM vw_AuctionDetails
    WHERE is_deleted  = 0
      AND is_approved = 1
      AND (@category IS NULL OR category = @category)
      AND (
            @status IS NULL
            OR (@status = 'Active' AND end_time > GETDATE())
            OR (@status = 'Closed' AND end_time <= GETDATE())
          )
    ORDER BY
        CASE WHEN end_time > GETDATE() THEN 0 ELSE 1 END,
        end_time ASC;
END;
GO

-- SP 8: Get my auctions (shows pending approval status too)
CREATE PROCEDURE sp_GetMyAuctions
    @seller_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        a.auction_id,
        i.title,
        i.category,
        a.current_price,
        a.end_time,
        a.is_approved,
        a.is_deleted,
        CASE
            WHEN a.is_deleted  = 1       THEN 'Deleted'
            WHEN a.is_approved = 0       THEN 'Pending Approval'
            WHEN a.end_time > GETDATE()  THEN 'Active'
            ELSE                              'Closed'
        END AS status,
        (SELECT COUNT(*) FROM Bids b WHERE b.auction_id = a.auction_id) AS total_bids,
        (SELECT TOP 1 u2.name
         FROM Bids b JOIN Users u2 ON b.user_id = u2.user_id
         WHERE b.auction_id = a.auction_id
         ORDER BY b.bid_amount DESC) AS winner_name
    FROM Auctions a
    JOIN Items i ON a.item_id = i.item_id
    WHERE i.seller_id = @seller_id
      AND a.is_deleted = 0
    ORDER BY a.created_at DESC;
END;
GO

-- SP 9: Get my bids
CREATE PROCEDURE sp_GetMyBids
    @user_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DISTINCT
        v.auction_id,
        v.title,
        v.current_price,
        v.status,
        v.end_time,
        v.total_bids,
        (SELECT MAX(b2.bid_amount)
         FROM Bids b2
         WHERE b2.auction_id = v.auction_id
           AND b2.user_id    = @user_id) AS my_bid,
        CASE
            WHEN v.winner_id = @user_id              THEN 'Winning'
            WHEN v.status = 'Closed'
             AND v.winner_id != @user_id             THEN 'Lost'
            ELSE                                          'Outbid'
        END AS bid_status
    FROM vw_AuctionDetails v
    JOIN Bids b ON b.auction_id = v.auction_id
    WHERE b.user_id   = @user_id
      AND v.is_deleted = 0
    ORDER BY v.end_time DESC;
END;
GO

-- SP 10: Get auction detail
CREATE PROCEDURE sp_GetAuctionDetail
    @auction_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_AuctionDetails WHERE auction_id = @auction_id;
END;
GO

-- SP 11: Get bid history for an auction
CREATE PROCEDURE sp_GetBidHistory
    @auction_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        u.name,
        b.bid_amount,
        b.bid_time,
        b.bid_id,
        RANK() OVER (ORDER BY b.bid_amount DESC) AS bid_rank
    FROM Bids b
    JOIN Users u ON b.user_id = u.user_id
    WHERE b.auction_id = @auction_id
    ORDER BY b.bid_amount DESC;
END;
GO

-- SP 12: Category report using ROLLUP
CREATE PROCEDURE sp_GetCategoryReport
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        ISNULL(i.category, 'ALL CATEGORIES') AS category,
        COUNT(DISTINCT a.auction_id)          AS total_auctions,
        COUNT(b.bid_id)                       AS total_bids,
        ISNULL(AVG(b.bid_amount), 0)          AS avg_bid,
        ISNULL(MAX(b.bid_amount), 0)          AS highest_bid,
        ISNULL(MIN(b.bid_amount), 0)          AS lowest_bid,
        ISNULL(SUM(b.bid_amount), 0)          AS total_value
    FROM Items i
    LEFT JOIN Auctions a ON i.item_id    = a.item_id
    LEFT JOIN Bids     b ON a.auction_id = b.auction_id
    GROUP BY ROLLUP(i.category)
    ORDER BY GROUPING(i.category), i.category;
END;
GO

-- SP 13: Auction stats (overall + CUBE breakdown)
CREATE PROCEDURE sp_GetAuctionStats
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        COUNT(DISTINCT a.auction_id)                                     AS total_auctions,
        COUNT(DISTINCT CASE WHEN a.end_time > GETDATE() THEN a.auction_id END) AS active_auctions,
        COUNT(DISTINCT CASE WHEN a.end_time <= GETDATE() THEN a.auction_id END) AS closed_auctions,
        COUNT(b.bid_id)                                                  AS total_bids,
        ISNULL(AVG(b.bid_amount), 0)                                     AS avg_bid_amount,
        ISNULL(MAX(b.bid_amount), 0)                                     AS highest_bid,
        COUNT(DISTINCT u.user_id)                                        AS total_users
    FROM Auctions a
    LEFT JOIN Bids  b ON a.auction_id = b.auction_id
    LEFT JOIN Users u ON u.is_active  = 1;

    SELECT
        ISNULL(i.category, 'ALL')                                        AS category,
        ISNULL(CASE WHEN a.end_time > GETDATE() THEN 'Active' ELSE 'Closed' END, 'ALL') AS auction_status,
        COUNT(b.bid_id)                                                  AS bid_count,
        ISNULL(SUM(b.bid_amount), 0)                                     AS total_bid_value
    FROM Items    i
    LEFT JOIN Auctions a ON i.item_id    = a.item_id
    LEFT JOIN Bids     b ON a.auction_id = b.auction_id
    GROUP BY CUBE(i.category,
                  CASE WHEN a.end_time > GETDATE() THEN 'Active' ELSE 'Closed' END)
    ORDER BY GROUPING(i.category),
             GROUPING(CASE WHEN a.end_time > GETDATE() THEN 'Active' ELSE 'Closed' END);
END;
GO

-- SP 14: Get pending auctions (admin view)
CREATE PROCEDURE sp_GetPendingAuctions
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        a.auction_id,
        i.title,
        i.description,
        i.category,
        i.starting_price,
        a.end_time,
        a.min_increment,
        u.name  AS seller_name,
        u.email AS seller_email,
        a.created_at
    FROM Auctions a
    JOIN Items i ON a.item_id    = i.item_id
    JOIN Users u ON i.seller_id  = u.user_id
    WHERE a.is_approved = 0
      AND a.is_deleted  = 0
    ORDER BY a.created_at ASC;
END;
GO

-- SP 15: Approve or reject an auction (admin only)
CREATE PROCEDURE sp_ReviewAuction
    @auction_id INT,
    @admin_id   INT,
    @approve    BIT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Users WHERE user_id = @admin_id AND role = 'admin')
    BEGIN
        RAISERROR('Unauthorized.', 16, 1); RETURN;
    END

    IF @approve = 1
    BEGIN
        UPDATE Auctions SET is_approved = 1 WHERE auction_id = @auction_id;
        INSERT INTO AuditLog (action, table_name, record_id, performed_by, details)
        VALUES ('AUCTION_APPROVED', 'Auctions', @auction_id, @admin_id,
                'Approved at ' + CONVERT(VARCHAR, GETDATE(), 120));
    END
    ELSE
    BEGIN
        UPDATE Auctions SET is_deleted = 1 WHERE auction_id = @auction_id;
        INSERT INTO AuditLog (action, table_name, record_id, performed_by, details)
        VALUES ('AUCTION_REJECTED', 'Auctions', @auction_id, @admin_id,
                'Rejected at ' + CONVERT(VARCHAR, GETDATE(), 120));
    END
END;
GO

-- SP 16: Request admin role (max 3 requests, bumps timer on re-request)
CREATE PROCEDURE sp_RequestAdminRole
    @user_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Users WHERE user_id = @user_id AND role = 'admin')
    BEGIN
        RAISERROR('You are already an admin.', 16, 1); RETURN;
    END

    DECLARE @existing_id     INT;
    DECLARE @existing_status VARCHAR(20);
    DECLARE @existing_count  INT;

    SELECT TOP 1
        @existing_id     = request_id,
        @existing_status = status,
        @existing_count  = request_count
    FROM AdminRequests
    WHERE user_id = @user_id
    ORDER BY updated_at DESC;

    IF @existing_status = 'approved'
    BEGIN
        RAISERROR('Your request was already approved. Please log out and back in.', 16, 1); RETURN;
    END

    IF @existing_status = 'pending'
    BEGIN
        IF @existing_count >= 3
        BEGIN
            RAISERROR('You have reached the maximum of 3 admin requests.', 16, 1); RETURN;
        END
        UPDATE AdminRequests
        SET updated_at    = GETDATE(),
            request_count = request_count + 1
        WHERE request_id = @existing_id;
        RETURN;
    END

    IF @existing_count >= 3
    BEGIN
        RAISERROR('You have reached the maximum of 3 admin requests.', 16, 1); RETURN;
    END

    INSERT INTO AdminRequests (user_id, requested_at, updated_at, status, request_count)
    VALUES (@user_id, GETDATE(), GETDATE(), 'pending', ISNULL(@existing_count, 0) + 1);
END;
GO

-- SP 17: Admin reviews an admin role request
CREATE PROCEDURE sp_ReviewAdminRequest
    @request_id INT,
    @admin_id   INT,
    @approve    BIT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Users WHERE user_id = @admin_id AND role = 'admin')
    BEGIN
        RAISERROR('Unauthorized.', 16, 1); RETURN;
    END

    DECLARE @target_user_id INT;
    SELECT @target_user_id = user_id FROM AdminRequests WHERE request_id = @request_id;

    IF @target_user_id IS NULL
    BEGIN
        RAISERROR('Request not found.', 16, 1); RETURN;
    END

    IF @approve = 1
    BEGIN
        UPDATE Users SET role = 'admin' WHERE user_id = @target_user_id;
        UPDATE AdminRequests
        SET status = 'approved', reviewed_by = @admin_id, reviewed_at = GETDATE()
        WHERE request_id = @request_id;

        INSERT INTO AuditLog (action, table_name, record_id, performed_by, details)
        VALUES ('ADMIN_ROLE_GRANTED', 'Users', @target_user_id, @admin_id,
                'Admin role granted at ' + CONVERT(VARCHAR, GETDATE(), 120));
    END
    ELSE
    BEGIN
        UPDATE AdminRequests
        SET status = 'rejected', reviewed_by = @admin_id, reviewed_at = GETDATE()
        WHERE request_id = @request_id;
    END
END;
GO

-- SP 18: Get pending admin role requests
CREATE PROCEDURE sp_GetPendingAdminRequests
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        ar.request_id,
        ar.user_id,
        u.name,
        u.email,
        u.phone,
        u.created_at    AS member_since,
        ar.requested_at,
        ar.updated_at,
        ar.request_count
    FROM AdminRequests ar
    JOIN Users u ON ar.user_id = u.user_id
    WHERE ar.status = 'pending'
    ORDER BY ar.updated_at DESC;
END;
GO

-- =============================================
-- GRANT PERMISSIONS
-- =============================================
GRANT EXECUTE TO [IIS APPPOOL\AuctionSite];
GRANT SELECT ON vw_AuctionDetails TO [IIS APPPOOL\AuctionSite];
GRANT SELECT ON vw_BidLeaderboard TO [IIS APPPOOL\AuctionSite];
GRANT SELECT ON vw_UserStats      TO [IIS APPPOOL\AuctionSite];
GO
