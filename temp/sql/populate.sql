-- Run after create-n-populate. Each execution appends 100,000 generated rows per table.
SET XACT_ABORT ON;

BEGIN TRANSACTION;

IF NOT EXISTS (SELECT 1 FROM dbo.DatetimeDemoSchedule)
BEGIN
    INSERT INTO dbo.DatetimeDemoSchedule
    (
        SampleCode, Notes, CreatedAt, UpdatedAt, ScheduledAt, StartedAt,
        CompletedAt, ReviewedAt, ApprovedAt, PublishedAt, ArchivedAt,
        ReminderAt, WindowOpensAt, WindowClosesAt
    )
    SELECT
        v.SampleCode,
        v.Notes,
        DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112)),
        DATEADD(MINUTE, 15, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112)),
        DATEADD(MINUTE, 5, DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112))),
        CASE WHEN v.DayOffset % 4 = 1 THEN NULL ELSE
            DATEADD(MINUTE, 60, DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112))) END,
        DATEADD(MINUTE, 90, DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(MINUTE, 120, DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(DAY, v.DayOffset + 2, CONVERT(DATETIME, '20240101', 112)),
        DATEADD(YEAR, 1, DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(HOUR, 9, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112)),
        DATEADD(HOUR, 3, DATEADD(DAY, v.DayOffset + 1, CONVERT(DATETIME, '20240101', 112)))
    FROM (VALUES
        ('SCH-001', 'Completed event', 0),
        ('SCH-002', 'Awaiting completion', 1),
        ('SCH-003', 'Completed event', 2),
        ('SCH-004', 'Completed event', 3),
        ('SCH-005', 'Awaiting completion', 4),
        ('SCH-006', 'Completed event', 5),
        ('SCH-007', 'Completed event', 6),
        ('SCH-008', 'Awaiting completion', 7),
        ('SCH-009', 'Completed event', 8),
        ('SCH-010', 'Completed event', 9)
    ) AS v(SampleCode, Notes, DayOffset);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.DatetimeDemoSensorReadings)
BEGIN
    INSERT INTO dbo.DatetimeDemoSensorReadings
    (
        SensorName, ReadingValue, CapturedAt, ReceivedAt, ProcessedAt,
        ValidatedAt, AggregatedAt, ExportedAt, RetentionEndsAt,
        CalibrationAt, MaintenanceAt, AlertAt, WindowStartAt, WindowEndAt
    )
    SELECT
        v.SensorName,
        v.ReadingValue,
        DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112)),
        DATEADD(SECOND, 2, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(SECOND, 5, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(SECOND, 8, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        CASE WHEN v.DayOffset % 4 = 1 THEN NULL ELSE
            DATEADD(MINUTE, 5, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))) END,
        DATEADD(HOUR, 1, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(YEAR, 1, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(DAY, v.DayOffset - 30, CONVERT(DATETIME, '20240101', 112)),
        DATEADD(MONTH, 1, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(MINUTE, 10, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112))),
        DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112)),
        DATEADD(MINUTE, 5, DATEADD(DAY, v.DayOffset, CONVERT(DATETIME, '20240101', 112)))
    FROM (VALUES
        ('North-01', 21.375, 0),
        ('North-02', 19.820, 1),
        ('East-01', 24.125, 2),
        ('East-02', 22.640, 3),
        ('South-01', 20.050, 4),
        ('South-02', 18.930, 5),
        ('West-01', 23.410, 6),
        ('West-02', 25.775, 7),
        ('Central-01', 17.660, 8),
        ('Central-02', 26.300, 9)
    ) AS v(SensorName, ReadingValue, DayOffset);
END;

IF OBJECT_ID(N'tempdb..#DemoNumbers') IS NOT NULL
    DROP TABLE #DemoNumbers;

CREATE TABLE #DemoNumbers (N INT NOT NULL);

INSERT INTO #DemoNumbers (N)
SELECT ones.Digit
    + tens.Digit * 10
    + hundreds.Digit * 100
    + thousands.Digit * 1000
    + tenThousands.Digit * 10000
    + 1
FROM (VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9)) AS ones(Digit)
CROSS JOIN (VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9)) AS tens(Digit)
CROSS JOIN (VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9)) AS hundreds(Digit)
CROSS JOIN (VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9)) AS thousands(Digit)
CROSS JOIN (VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9)) AS tenThousands(Digit);

INSERT INTO dbo.DatetimeDemoSchedule
(
    SampleCode, Notes, CreatedAt, UpdatedAt, ScheduledAt, StartedAt,
    CompletedAt, ReviewedAt, ApprovedAt, PublishedAt, ArchivedAt,
    ReminderAt, WindowOpensAt, WindowClosesAt
)
SELECT
    'SCH-BULK-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    'Generated demo row',
    DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, n.N + 5, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(DAY, n.N + 1, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, n.N + 5, DATEADD(DAY, 1, CONVERT(DATETIME, '20240101', 112))),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE
        DATEADD(MINUTE, n.N + 60, DATEADD(DAY, 1, CONVERT(DATETIME, '20240101', 112))) END,
    DATEADD(MINUTE, n.N + 90, DATEADD(DAY, 1, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(MINUTE, n.N + 120, DATEADD(DAY, 1, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(DAY, n.N + 2, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(YEAR, 1, DATEADD(DAY, n.N + 1, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(HOUR, 9, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(DAY, n.N + 1, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(HOUR, 3, DATEADD(DAY, n.N + 1, CONVERT(DATETIME, '20240101', 112)))
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoSensorReadings
(
    SensorName, ReadingValue, CapturedAt, ReceivedAt, ProcessedAt,
    ValidatedAt, AggregatedAt, ExportedAt, RetentionEndsAt,
    CalibrationAt, MaintenanceAt, AlertAt, WindowStartAt, WindowEndAt
)
SELECT
    'Sensor-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    CONVERT(DECIMAL(9, 3), n.N / 10.0),
    DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(SECOND, 2, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(SECOND, 5, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(SECOND, 8, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE
        DATEADD(MINUTE, 5, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))) END,
    DATEADD(HOUR, 1, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(YEAR, 1, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(DAY, n.N - 30, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MONTH, 1, DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112))),
    DATEADD(MINUTE, n.N + 10, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, n.N + 5, CONVERT(DATETIME, '20240101', 112))
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoVisits (VisitorName, VisitAt, CheckInAt, CheckOutAt)
SELECT
    'Visitor-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(HOUR, 9, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112))),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE
        DATEADD(MINUTE, 90, DATEADD(HOUR, 9, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)))) END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoInvoices (InvoiceStatus, IssuedAt, DueAt, PaidAt)
SELECT
    CASE WHEN n.N % 3 = 0 THEN 'Paid' ELSE 'Open' END,
    DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(DAY, n.N + 30, CONVERT(DATETIME, '20240101', 112)),
    CASE WHEN n.N % 3 = 0 THEN DATEADD(DAY, n.N + 10, CONVERT(DATETIME, '20240101', 112)) ELSE NULL END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoMessages (SenderName, SentAt, DeliveredAt, ReadAt)
SELECT
    'Sender-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, n.N + 2, CONVERT(DATETIME, '20240101', 112)),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE DATEADD(MINUTE, n.N + 10, CONVERT(DATETIME, '20240101', 112)) END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoShipments (TrackingCode, CreatedAt, ShippedAt, DeliveredAt)
SELECT
    'TRK-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(DAY, n.N + 1, CONVERT(DATETIME, '20240101', 112)),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE DATEADD(DAY, n.N + 3, CONVERT(DATETIME, '20240101', 112)) END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoAppointments (CustomerName, BookedAt, AppointmentAt, CancelledAt)
SELECT
    'Customer-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(DAY, n.N + 7, CONVERT(DATETIME, '20240101', 112)),
    CASE WHEN n.N % 20 = 0 THEN DATEADD(DAY, n.N + 5, CONVERT(DATETIME, '20240101', 112)) ELSE NULL END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoMaintenanceLogs (AssetName, ReportedAt, StartedAt, CompletedAt)
SELECT
    'Asset-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(HOUR, 1, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112))),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE DATEADD(HOUR, 3, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112))) END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoPayments (PaymentMethod, AttemptedAt, ProcessedAt, ReversedAt)
SELECT
    CASE n.N % 3 WHEN 0 THEN 'Card' WHEN 1 THEN 'Cash' ELSE 'Transfer' END,
    DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, n.N + 1, CONVERT(DATETIME, '20240101', 112)),
    CASE WHEN n.N % 20 = 0 THEN DATEADD(MINUTE, n.N + 5, CONVERT(DATETIME, '20240101', 112)) ELSE NULL END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoUserSessions (UserName, LoginAt, LastActivityAt, LogoutAt)
SELECT
    'User-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    DATEADD(MINUTE, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, n.N + 45, CONVERT(DATETIME, '20240101', 112)),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE DATEADD(MINUTE, n.N + 60, CONVERT(DATETIME, '20240101', 112)) END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoInventorySnapshots (WarehouseName, CapturedAt, ImportedAt, PublishedAt)
SELECT
    'Warehouse-' + RIGHT('000000' + CONVERT(VARCHAR(6), n.N), 6),
    DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(MINUTE, 3, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112))),
    CASE WHEN n.N % 10 = 0 THEN NULL ELSE DATEADD(MINUTE, 10, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112))) END
FROM #DemoNumbers AS n;

INSERT INTO dbo.DatetimeDemoSupportTickets (TicketStatus, OpenedAt, UpdatedAt, ResolvedAt)
SELECT
    CASE WHEN n.N % 4 = 0 THEN 'Resolved' ELSE 'Open' END,
    DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112)),
    DATEADD(HOUR, 1, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112))),
    CASE WHEN n.N % 4 = 0 THEN DATEADD(HOUR, 4, DATEADD(DAY, n.N, CONVERT(DATETIME, '20240101', 112))) ELSE NULL END
FROM #DemoNumbers AS n;

DROP TABLE #DemoNumbers;

COMMIT TRANSACTION;
