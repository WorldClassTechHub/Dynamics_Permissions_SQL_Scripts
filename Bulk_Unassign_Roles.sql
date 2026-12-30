-- Mass unassign roles
-- Allows for selecting "replacement" roles as well.

USE DYNAMICS;
SET XACT_ABORT ON;

DECLARE @CompanyID SMALLINT = 8;
DECLARE @ReplacementRole VARCHAR(100) = 'QUALITY_STD';
DECLARE @Commit BIT = 0;

DECLARE @Users TABLE (
    USERID VARCHAR(15) PRIMARY KEY
);

DECLARE @Roles TABLE (
    SECURITYROLEID VARCHAR(100) PRIMARY KEY
);

INSERT INTO @Users VALUES
    ('User1'),
    ('User2');

INSERT INTO @Roles VALUES
    ('MFG ADMIN*'),
    ('WAREHOUSE MANAGER*'),
    ('ORDER PROCESSOR*'),
    ('SHIPPING AND RECEIVING*');

IF EXISTS (
    SELECT 1 FROM @Roles
    WHERE SECURITYROLEID IN (
        'POWERUSER', 'SUPERUSER', @ReplacementRole
    )
)
    THROW 50001, 'Protected or replacement role selected.', 1;

IF EXISTS (
    SELECT 1 FROM @Users U
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.SY10500 R
        WHERE R.USERID = U.USERID
          AND R.CMPANYID = @CompanyID
          AND R.SECURITYROLEID = @ReplacementRole
    )
)
    THROW 50002, 'Replacement role missing for a user.', 1;

BEGIN TRANSACTION;

DELETE A
OUTPUT DELETED.*
FROM dbo.SY10500 A
JOIN @Users U ON A.USERID = U.USERID
JOIN @Roles R ON A.SECURITYROLEID = R.SECURITYROLEID
WHERE A.CMPANYID = @CompanyID
  AND A.USERID NOT IN ('sa', 'DYNSA')
  AND A.USERID <> ORIGINAL_LOGIN();

IF @Commit = 1
    COMMIT;
ELSE
    ROLLBACK;