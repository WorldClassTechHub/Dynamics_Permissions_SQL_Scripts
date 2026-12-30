-- Bulk Role assignment

USE DYNAMICS;
SET XACT_ABORT ON;

DECLARE @CompanyID SMALLINT = 8;
DECLARE @RoleID VARCHAR(100) = 'QUALITY_STD';
DECLARE @Commit BIT = 0;

DECLARE @Users TABLE (
    USERID VARCHAR(15) PRIMARY KEY
);

INSERT INTO @Users VALUES
    ('User1'),
    ('User2'),
    ('User3');

IF @RoleID IN ('POWERUSER', 'SUPERUSER')
    THROW 50001, 'Protected role selected.', 1;

IF NOT EXISTS (
    SELECT 1 FROM dbo.SY09100
    WHERE SECURITYROLEID = @RoleID
)
    THROW 50002, 'Role does not exist.', 1;

IF EXISTS (
    SELECT 1
    FROM @Users X
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.SY01400 U
        JOIN dbo.SY60100 A ON U.USERID = A.USERID
        WHERE U.USERID = X.USERID
          AND A.CMPANYID = @CompanyID
    )
)
    THROW 50003, 'Invalid user or missing company access.', 1;

BEGIN TRANSACTION;

INSERT INTO dbo.SY10500 (
    USERID,
    CMPANYID,
    SECURITYROLEID
)
OUTPUT INSERTED.*
SELECT
    U.USERID,
    @CompanyID,
    @RoleID
FROM @Users U
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.SY10500 R WITH (UPDLOCK, HOLDLOCK)
    WHERE R.USERID = U.USERID
      AND R.CMPANYID = @CompanyID
      AND R.SECURITYROLEID = @RoleID
);

IF @Commit = 1
    COMMIT;
ELSE
    ROLLBACK;