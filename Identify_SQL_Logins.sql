-- Find matching SQL server logins.

SELECT
    U.USERID,
    L.name AS SQLLogin,
    L.type_desc,
    L.is_disabled
FROM #TargetUsers U
LEFT JOIN sys.server_principals L
    ON RTRIM(U.USERID) = L.name;