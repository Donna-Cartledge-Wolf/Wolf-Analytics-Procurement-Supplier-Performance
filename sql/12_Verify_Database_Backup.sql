-- Wolf Analytics | Optional local backup verification
-- Replace the example path with an existing backup on the SQL Server host.
-- The SQL Server service account must have read access to the file.
-- This does not restore the database. No backup file is distributed here.
USE master;
GO

DECLARE @BackupPath nvarchar(4000) =
    N'C:\SQLBackups\WolfAnalytics_Procurement.bak';

RESTORE VERIFYONLY FROM DISK = @BackupPath;
GO
