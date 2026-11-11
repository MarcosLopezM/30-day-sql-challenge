-- Day 25: Views and Materialised Views - Setup Script
-- 30 Day SQL Challenge | Stephen | Data

DROP MATERIALIZED VIEW IF EXISTS mv_quarterly_desk_summary;
DROP MATERIALIZED VIEW IF EXISTS mv_city_rents;
DROP VIEW IF EXISTS vw_reportable_trades CASCADE;
DROP VIEW IF EXISTS vw_leeds_2bed_under_1300;
DROP VIEW IF EXISTS vw_available_listings CASCADE;
DROP TABLE IF EXISTS property_listings;
DROP TABLE IF EXISTS trade_data;

-- ============================================
-- TEACHING: the property listings
-- ============================================

-- property_listings: one row per rental property on a lettings website
-- is_available = FALSE means the property has already been let
CREATE TABLE property_listings (
    listing_id    INTEGER     PRIMARY KEY,
    area          VARCHAR(50) NOT NULL,
    city          VARCHAR(50) NOT NULL,
    property_type VARCHAR(10) NOT NULL,
    bedrooms      INTEGER     NOT NULL,
    monthly_rent  INTEGER     NOT NULL,
    is_available  BOOLEAN     NOT NULL DEFAULT TRUE,
    listed_date   DATE        NOT NULL
);

INSERT INTO property_listings
    (listing_id, area, city, property_type, bedrooms, monthly_rent, is_available, listed_date) VALUES
    ( 1, 'Headingley',      'Leeds',   'flat',  2, 1150, TRUE,  '2026-09-01'),
    ( 2, 'Chapel Allerton', 'Leeds',   'house', 3, 1450, TRUE,  '2026-09-03'),
    ( 3, 'Kirkstall',       'Leeds',   'flat',  1,  850, FALSE, '2026-08-20'),
    ( 4, 'Roundhay',        'Leeds',   'flat',  2, 1250, TRUE,  '2026-09-10'),
    ( 5, 'Clifton',         'Bristol', 'flat',  2, 1600, TRUE,  '2026-09-02'),
    ( 6, 'Bedminster',      'Bristol', 'flat',  1, 1100, TRUE,  '2026-09-12'),
    ( 7, 'Redland',         'Bristol', 'house', 3, 2100, FALSE, '2026-08-25'),
    ( 8, 'Southville',      'Bristol', 'flat',  2, 1350, TRUE,  '2026-09-15'),
    ( 9, 'Finnieston',      'Glasgow', 'flat',  2, 1050, TRUE,  '2026-09-05'),
    (10, 'Dennistoun',      'Glasgow', 'flat',  1,  750, TRUE,  '2026-09-08'),
    (11, 'Shawlands',       'Glasgow', 'house', 3, 1300, FALSE, '2026-08-28'),
    (12, 'Partick',         'Glasgow', 'flat',  2,  950, TRUE,  '2026-09-18');

-- ============================================
-- EXERCISE: the regulatory trade report
-- ============================================

-- trade_data: one row per trade booked by the firm's three trading desks
-- status 'cancelled' and is_test = TRUE trades must NEVER reach the regulator
CREATE TABLE trade_data (
    trade_id      VARCHAR(10) PRIMARY KEY,
    trade_date    DATE        NOT NULL,
    desk          VARCHAR(20) NOT NULL,
    instrument    VARCHAR(30) NOT NULL,
    side          VARCHAR(4)  NOT NULL,
    notional_gbp  BIGINT      NOT NULL,
    status        VARCHAR(10) NOT NULL,
    is_test       BOOLEAN     NOT NULL DEFAULT FALSE
);

INSERT INTO trade_data
    (trade_id, trade_date, desk, instrument, side, notional_gbp, status, is_test) VALUES
    ('T-1001', '2026-04-14', 'Equities', 'UK equity basket', 'BUY',   250000, 'settled',   FALSE),
    ('T-1002', '2026-05-20', 'Rates',    'Gilt 2030',        'SELL', 1000000, 'settled',   FALSE),
    ('T-1003', '2026-06-11', 'FX',       'GBP/USD',          'BUY',   500000, 'settled',   FALSE),
    ('T-1004', '2026-06-25', 'Equities', 'UK equity basket', 'SELL',  150000, 'cancelled', FALSE),
    ('T-1005', '2026-07-02', 'Equities', 'UK equity basket', 'BUY',   300000, 'settled',   FALSE),
    ('T-1006', '2026-07-09', 'FX',       'GBP/EUR',          'SELL',  750000, 'settled',   FALSE),
    ('T-1007', '2026-07-15', 'Rates',    'Gilt 2035',        'BUY',  2000000, 'settled',   FALSE),
    ('T-1008', '2026-07-22', 'Equities', 'UK equity basket', 'SELL',  120000, 'cancelled', FALSE),
    ('T-1009', '2026-08-03', 'FX',       'GBP/USD',          'BUY',   400000, 'settled',   FALSE),
    ('T-1010', '2026-08-12', 'Equities', 'UK equity basket', 'BUY',   180000, 'settled',   TRUE),
    ('T-1011', '2026-08-19', 'Rates',    'Gilt 2030',        'SELL', 1500000, 'settled',   FALSE),
    ('T-1012', '2026-08-27', 'Equities', 'US equity basket', 'BUY',   220000, 'settled',   FALSE),
    ('T-1013', '2026-09-04', 'FX',       'GBP/EUR',          'SELL',  600000, 'cancelled', FALSE),
    ('T-1014', '2026-09-10', 'Rates',    'Gilt 2035',        'BUY',  1250000, 'settled',   FALSE),
    ('T-1015', '2026-09-17', 'Equities', 'US equity basket', 'SELL',  280000, 'settled',   FALSE),
    ('T-1016', '2026-09-24', 'FX',       'GBP/USD',          'BUY',   350000, 'settled',   FALSE),
    ('T-1017', '2026-09-29', 'Rates',    'Gilt 2030',        'SELL',  900000, 'settled',   TRUE);

SELECT 'property_listings' AS table_name, COUNT(*) AS row_count FROM property_listings
UNION ALL SELECT 'available listings', COUNT(*) FROM property_listings WHERE is_available
UNION ALL SELECT 'trade_data',         COUNT(*) FROM trade_data
UNION ALL SELECT 'cancelled trades',   COUNT(*) FROM trade_data WHERE status = 'cancelled'
UNION ALL SELECT 'test trades',        COUNT(*) FROM trade_data WHERE is_test
UNION ALL SELECT 'reportable trades',  COUNT(*) FROM trade_data WHERE status <> 'cancelled' AND NOT is_test;