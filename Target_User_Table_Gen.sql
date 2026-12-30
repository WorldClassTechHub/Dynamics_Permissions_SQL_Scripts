-- SQL Script for generating/dropping temp table and inserting the target users.

USE DYNAMICS;

DROP TABLE IF EXISTS #TargetUsers;

CREATE TABLE #TargetUsers (
    USERID VARCHAR(15) COLLATE DATABASE_DEFAULT PRIMARY KEY
);
