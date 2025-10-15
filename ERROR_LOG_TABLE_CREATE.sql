-- =================================================================
-- Create Table Script for: dbo.ErrorLog
-- Description:
-- This table is designed to capture detailed information about any
-- errors that occur within the database stored procedures.
-- =================================================================

-- Drop the table if it already exists to allow for recreation.
IF OBJECT_ID('dbo.ErrorLog', 'U') IS NOT NULL
    DROP TABLE dbo.ErrorLog;
GO

CREATE TABLE dbo.ErrorLog
(
    [ErrorLogID]        INT             IDENTITY(1,1) PRIMARY KEY,
    [ErrorTimestamp]    DATETIME        NOT NULL DEFAULT GETDATE(),
    [UserName]          NVARCHAR(128)   NOT NULL,
    [ErrorNumber]       INT             NOT NULL,
    [ErrorSeverity]     INT             NOT NULL,
    [ErrorState]        INT             NOT NULL,
    [ErrorProcedure]    NVARCHAR(128)   NULL, -- The stored procedure where the error occurred
    [ErrorLine]         INT             NULL, -- The line number where the error occurred
    [ErrorMessage]      NVARCHAR(4000)  NOT NULL  -- The detailed error message
);
GO

PRINT 'Table "dbo.ErrorLog" created successfully.';
GO
