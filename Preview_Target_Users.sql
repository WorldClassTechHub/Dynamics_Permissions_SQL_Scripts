-- Preview users scheduled for deletion and their roles.

SELECT
    X.USERID,
    U.USERNAME,
    CASE WHEN U.USERID IS NULL THEN 'Not found'
         ELSE 'Exists' END AS GPAccount,
    (
        SELECT COUNT(*)
        FROM dbo.SY60100 A
        WHERE A.USERID = X.USERID
    ) AS CompanyCount,
    (
        SELECT COUNT(*)
        FROM dbo.SY10500 R
        WHERE R.USERID = X.USERID
    ) AS RoleCount,
    CASE WHEN EXISTS (
        SELECT 1 FROM dbo.ACTIVITY A
        WHERE A.USERID = X.USERID
    ) THEN 'YES' ELSE 'NO' END AS ActiveSession,
    CASE WHEN EXISTS (
        SELECT 1 FROM dbo.SY10500 R
        WHERE R.USERID = X.USERID
          AND R.SECURITYROLEID IN ('POWERUSER', 'SUPERUSER')
    ) THEN 'YES' ELSE 'NO' END AS ElevatedPermissions
FROM #TargetUsers X
LEFT JOIN dbo.SY01400 U
    ON X.USERID = U.USERID
ORDER BY X.USERID;