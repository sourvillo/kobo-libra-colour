CREATE TABLE content (
    Title TEXT,
    Attribution TEXT,
    LastTimeFinishedReading TEXT,
    DateLastRead TEXT,
    TimeSpentReading INTEGER,
    ReadStatus INTEGER,
    ContentType INTEGER,
    BookID TEXT
);
CREATE TABLE AnalyticsEvents (Type TEXT, Attributes TEXT, Timestamp TEXT);
CREATE TABLE Bookmark (DateCreated TEXT, Text TEXT, Hidden);

INSERT INTO content VALUES
    ('Станция у моря', 'Лев Невский', datetime('now','-1 hour'), datetime('now'), 3900, 2, 6, NULL),
    ('Станция у моря', 'Лев Невский', datetime('now','-1 hour'), datetime('now'), 4000, 2, 6, NULL),
    ('Сад на крыше', 'Мира Ветрова', '2025-10-13T18:42:00Z', '2025-10-13T18:42:00Z', 810, 2, 6, NULL),
    ('Ночная переправа', 'Анна Речная', NULL, datetime('now'), 1200, 1, 6, NULL);

INSERT INTO AnalyticsEvents VALUES
    ('FinishedReadingBook', '{"title":"Станция у моря","author":"Лев Невский"}', datetime('now','-2 hours'));
INSERT INTO Bookmark VALUES (datetime('now'), 'У моря светало', 0), (datetime('now'), 'Скрытая запись', 1);
