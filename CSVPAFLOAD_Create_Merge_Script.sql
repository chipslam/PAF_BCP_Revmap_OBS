-- =================================================================
-- Enterprise ETL and Auditing Script
-- Description: This script sets up a professional-grade ETL framework.
--              1. Creates separate schemas for staging (stg) and production (dbo).
--              2. Creates the staging table, final production table, and a detailed change log table.
--              3. Provides an advanced MERGE statement that synchronizes data and
--                 logs all INSERTs, UPDATEs, and DELETEs comprehensively.
-- =================================================================

-- == Part 1: Schema and Table Creation ==

PRINT 'Part 1: Creating Schema and Tables...';
GO

-- Create the 'stg' (staging) schema if it doesn't already exist.
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'stg')
BEGIN
    EXEC('CREATE SCHEMA stg');
    PRINT 'Schema "stg" created.';
END
GO

-- 1.1: Create the Staging Table in the 'stg' schema.
PRINT 'Creating Staging Table: [stg].[CSVPAFLOAD]';
IF OBJECT_ID('stg.CSVPAFLOAD', 'U') IS NOT NULL
    DROP TABLE stg.CSVPAFLOAD;
GO

CREATE TABLE stg.CSVPAFLOAD
(
    [Postcode]                  NVARCHAR(20)     NULL,
    [PostTown]                  NVARCHAR(100)    NULL,
    [DependantLocality]         NVARCHAR(100)    NULL,
    [DoubleDependantLocality]   NVARCHAR(100)    NULL,
    [ThoroughfareDescriptor]    NVARCHAR(100)    NULL,
    [DepThoroughfareDescriptor] NVARCHAR(100)    NULL,
    [Buildingnumber]            NVARCHAR(20)     NULL,
    [BuildingName]              NVARCHAR(100)    NULL,
    [SubBuildingName]           NVARCHAR(100)    NULL,
    [POBox]                     NVARCHAR(20)     NULL,
    [DepartmentName]            NVARCHAR(100)    NULL,
    [OrganisationName]          NVARCHAR(100)    NULL,
    [UDPRN]                     NVARCHAR(20)     NULL,
    [PostCodeType]              NVARCHAR(10)     NULL,
    [SUOrgIndicator]            NVARCHAR(10)     NULL,
    [DelPointSuffix]            NVARCHAR(10)     NULL,
    [SCRAP1]                    NVARCHAR(255)    NULL,
    [SCRAP2]                    NVARCHAR(255)    NULL,
    [SCRAP3]                    NVARCHAR(255)    NULL,
    [SCRAP4]                    NVARCHAR(255)    NULL,
    [RowHash]                   NVARCHAR(64)     NULL,
    [Outcode]                   NVARCHAR(10)     NULL,
    [Incode]                    NVARCHAR(10)     NULL,
    [AuditKey]                  INT             NULL,
    [Username]                  NVARCHAR(50)     NULL,
    [CreatedDatetime]           DATETIME        NULL
);
GO

-- Create the necessary non-clustered index on the staging table for MERGE performance.
CREATE NONCLUSTERED INDEX IX_stg_CSVPAFLOAD_UDPRN ON stg.CSVPAFLOAD (UDPRN ASC);
GO
PRINT 'Table "stg.CSVPAFLOAD" and its index created successfully.';
GO

-- 1.2: Create the Final Production Table in the 'dbo' schema.
PRINT 'Creating Final Production Table: [dbo].[CSVPAFLOAD]';
IF OBJECT_ID('dbo.CSVPAFLOAD', 'U') IS NOT NULL
    DROP TABLE dbo.CSVPAFLOAD;
GO

CREATE TABLE dbo.CSVPAFLOAD
(
    [Postcode]                  NVARCHAR(20)     NULL,
    [PostTown]                  NVARCHAR(100)    NULL,
    [DependantLocality]         NVARCHAR(100)    NULL,
    [DoubleDependantLocality]   NVARCHAR(100)    NULL,
    [ThoroughfareDescriptor]    NVARCHAR(100)    NULL,
    [DepThoroughfareDescriptor] NVARCHAR(100)    NULL,
    [Buildingnumber]            NVARCHAR(20)     NULL,
    [BuildingName]              NVARCHAR(100)    NULL,
    [SubBuildingName]           NVARCHAR(100)    NULL,
    [POBox]                     NVARCHAR(20)     NULL,
    [DepartmentName]            NVARCHAR(100)    NULL,
    [OrganisationName]          NVARCHAR(100)    NULL,
    [UDPRN]                     NVARCHAR(20)     NOT NULL,
    [PostCodeType]              NVARCHAR(10)     NULL,
    [SUOrgIndicator]            NVARCHAR(10)     NULL,
    [DelPointSuffix]            NVARCHAR(10)     NULL,
    [SCRAP1]                    NVARCHAR(255)    NULL,
    [SCRAP2]                    NVARCHAR(255)    NULL,
    [SCRAP3]                    NVARCHAR(255)    NULL,
    [SCRAP4]                    NVARCHAR(255)    NULL,
    [RowHash]                   NVARCHAR(64)     NULL,
    [Outcode]                   NVARCHAR(10)     NULL,
    [Incode]                    NVARCHAR(10)     NULL,
    [AuditKey]                  INT             NULL,
    [Username]                  NVARCHAR(50)     NULL,
    [CreatedDatetime]           DATETIME        NULL,
    CONSTRAINT PK_CSVPAFLOAD PRIMARY KEY CLUSTERED (UDPRN ASC)
);
GO
PRINT 'Table "dbo.CSVPAFLOAD" created successfully with a primary key.';
GO

-- 1.3: Create the Comprehensive Change Log Table.
PRINT 'Creating Comprehensive Change Log Table: [dbo].[CSVPAFLOAD_ChangeLog]';
IF OBJECT_ID('dbo.CSVPAFLOAD_ChangeLog', 'U') IS NOT NULL
    DROP TABLE dbo.CSVPAFLOAD_ChangeLog;
GO

CREATE TABLE dbo.CSVPAFLOAD_ChangeLog
(
    [ChangeLogID]               INT             IDENTITY(1,1) PRIMARY KEY,
    [ChangeType]                NVARCHAR(20)     NOT NULL, -- e.g., 'INSERT', 'DELETE', 'UPDATE_OLD', 'UPDATE_NEW'
    [ChangeTimestamp]           DATETIME        NOT NULL,
    [ExecutedBy]                NVARCHAR(128)    NULL,
    -- All original data columns to store the full record image
    [Postcode]                  NVARCHAR(20)     NULL,
    [PostTown]                  NVARCHAR(100)    NULL,
    [DependantLocality]         NVARCHAR(100)    NULL,
    [DoubleDependantLocality]   NVARCHAR(100)    NULL,
    [ThoroughfareDescriptor]    NVARCHAR(100)    NULL,
    [DepThoroughfareDescriptor] NVARCHAR(100)    NULL,
    [Buildingnumber]            NVARCHAR(20)     NULL,
    [BuildingName]              NVARCHAR(100)    NULL,
    [SubBuildingName]           NVARCHAR(100)    NULL,
    [POBox]                     NVARCHAR(20)     NULL,
    [DepartmentName]            NVARCHAR(100)    NULL,
    [OrganisationName]          NVARCHAR(100)    NULL,
    [UDPRN]                     NVARCHAR(20)     NOT NULL,
    [PostCodeType]              NVARCHAR(10)     NULL,
    [SUOrgIndicator]            NVARCHAR(10)     NULL,
    [DelPointSuffix]            NVARCHAR(10)     NULL,
    [SCRAP1]                    NVARCHAR(255)    NULL,
    [SCRAP2]                    NVARCHAR(255)    NULL,
    [SCRAP3]                    NVARCHAR(255)    NULL,
    [SCRAP4]                    NVARCHAR(255)    NULL,
    [RowHash]                   NVARCHAR(64)     NULL,
    [Outcode]                   NVARCHAR(10)     NULL,
    [Incode]                    NVARCHAR(10)     NULL,
    [AuditKey]                  INT             NULL,
    [Username]                  NVARCHAR(50)     NULL,
    [CreatedDatetime]           DATETIME        NULL
);
GO
PRINT 'Table "dbo.CSVPAFLOAD_ChangeLog" created successfully.';
GO

-- == Part 2: Advanced MERGE Statement with Comprehensive Logging ==
-- Note: This is a template. You would run this part in your SSIS package's
-- "Execute SQL Task" after the data flow has populated the staging table.

PRINT 'Part 2: Advanced MERGE Statement (Template).';
GO

-- Step 1: Declare a temporary in-memory table to capture all changes.
DECLARE @Changes TABLE(
    ChangeType NVARCHAR(20),
    -- All columns from BOTH the 'deleted' and 'inserted' virtual tables
    del_Postcode NVARCHAR(20), ins_Postcode NVARCHAR(20),
    del_PostTown NVARCHAR(100), ins_PostTown NVARCHAR(100),
    del_DependantLocality NVARCHAR(100), ins_DependantLocality NVARCHAR(100),
    del_DoubleDependantLocality NVARCHAR(100), ins_DoubleDependantLocality NVARCHAR(100),
    del_ThoroughfareDescriptor NVARCHAR(100), ins_ThoroughfareDescriptor NVARCHAR(100),
    del_DepThoroughfareDescriptor NVARCHAR(100), ins_DepThoroughfareDescriptor NVARCHAR(100),
    del_Buildingnumber NVARCHAR(20), ins_Buildingnumber NVARCHAR(20),
    del_BuildingName NVARCHAR(100), ins_BuildingName NVARCHAR(100),
    del_SubBuildingName NVARCHAR(100), ins_SubBuildingName NVARCHAR(100),
    del_POBox NVARCHAR(20), ins_POBox NVARCHAR(20),
    del_DepartmentName NVARCHAR(100), ins_DepartmentName NVARCHAR(100),
    del_OrganisationName NVARCHAR(100), ins_OrganisationName NVARCHAR(100),
    del_UDPRN NVARCHAR(20), ins_UDPRN NVARCHAR(20),
    del_PostCodeType NVARCHAR(10), ins_PostCodeType NVARCHAR(10),
    del_SUOrgIndicator NVARCHAR(10), ins_SUOrgIndicator NVARCHAR(10),
    del_DelPointSuffix NVARCHAR(10), ins_DelPointSuffix NVARCHAR(10),
    del_SCRAP1 NVARCHAR(255), ins_SCRAP1 NVARCHAR(255),
    del_SCRAP2 NVARCHAR(255), ins_SCRAP2 NVARCHAR(255),
    del_SCRAP3 NVARCHAR(255), ins_SCRAP3 NVARCHAR(255),
    del_SCRAP4 NVARCHAR(255), ins_SCRAP4 NVARCHAR(255),
    del_RowHash NVARCHAR(64), ins_RowHash NVARCHAR(64),
    del_Outcode NVARCHAR(10), ins_Outcode NVARCHAR(10),
    del_Incode NVARCHAR(10), ins_Incode NVARCHAR(10),
    del_AuditKey INT, ins_AuditKey INT,
    del_Username NVARCHAR(50), ins_Username NVARCHAR(50),
    del_CreatedDatetime DATETIME, ins_CreatedDatetime DATETIME
);

-- Step 2: Perform the MERGE operation.
MERGE dbo.CSVPAFLOAD AS Target
USING stg.CSVPAFLOAD AS Source
ON (Target.UDPRN = Source.UDPRN)

-- When a record is updated
WHEN MATCHED AND Target.RowHash <> Source.RowHash THEN
    UPDATE SET Target.Postcode=Source.Postcode, Target.PostTown=Source.PostTown, Target.DependantLocality=Source.DependantLocality, Target.DoubleDependantLocality=Source.DoubleDependantLocality, Target.ThoroughfareDescriptor=Source.ThoroughfareDescriptor, Target.DepThoroughfareDescriptor=Source.DepThoroughfareDescriptor, Target.Buildingnumber=Source.Buildingnumber, Target.BuildingName=Source.BuildingName, Target.SubBuildingName=Source.SubBuildingName, Target.POBox=Source.POBox, Target.DepartmentName=Source.DepartmentName, Target.OrganisationName=Source.OrganisationName, Target.PostCodeType=Source.PostCodeType, Target.SUOrgIndicator=Source.SUOrgIndicator, Target.DelPointSuffix=Source.DelPointSuffix, Target.SCRAP1=Source.SCRAP1, Target.SCRAP2=Source.SCRAP2, Target.SCRAP3=Source.SCRAP3, Target.SCRAP4=Source.SCRAP4, Target.RowHash=Source.RowHash, Target.Outcode=Source.Outcode, Target.Incode=Source.Incode, Target.AuditKey=Source.AuditKey, Target.Username=Source.Username, Target.CreatedDatetime=Source.CreatedDatetime

-- When a record is new
WHEN NOT MATCHED BY TARGET THEN
    INSERT (Postcode, PostTown, DependantLocality, DoubleDependantLocality, ThoroughfareDescriptor, DepThoroughfareDescriptor, Buildingnumber, BuildingName, SubBuildingName, POBox, DepartmentName, OrganisationName, UDPRN, PostCodeType, SUOrgIndicator, DelPointSuffix, SCRAP1, SCRAP2, SCRAP3, SCRAP4, RowHash, Outcode, Incode, AuditKey, Username, CreatedDatetime)
    VALUES (Source.Postcode, Source.PostTown, Source.DependantLocality, Source.DoubleDependantLocality, Source.ThoroughfareDescriptor, Source.DepThoroughfareDescriptor, Source.Buildingnumber, Source.BuildingName, Source.SubBuildingName, Source.POBox, Source.DepartmentName, Source.OrganisationName, Source.UDPRN, Source.PostCodeType, Source.SUOrgIndicator, Source.DelPointSuffix, Source.SCRAP1, Source.SCRAP2, Source.SCRAP3, Source.SCRAP4, Source.RowHash, Source.Outcode, Source.Incode, Source.AuditKey, Source.Username, Source.CreatedDatetime)

-- When a record is deleted
WHEN NOT MATCHED BY SOURCE THEN
    DELETE

-- Capture all changes into the temporary table variable
OUTPUT
    $action,
    deleted.Postcode, inserted.Postcode, deleted.PostTown, inserted.PostTown, deleted.DependantLocality,
    inserted.DependantLocality, deleted.DoubleDependantLocality, inserted.DoubleDependantLocality,
    deleted.ThoroughfareDescriptor, inserted.ThoroughfareDescriptor, deleted.DepThoroughfareDescriptor,
    inserted.DepThoroughfareDescriptor, deleted.Buildingnumber, inserted.Buildingnumber, deleted.BuildingName,
    inserted.BuildingName, deleted.SubBuildingName, inserted.SubBuildingName, deleted.POBox, inserted.POBox,
    deleted.DepartmentName, inserted.DepartmentName, deleted.OrganisationName, inserted.OrganisationName,
    deleted.UDPRN, inserted.UDPRN, deleted.PostCodeType, inserted.PostCodeType, deleted.SUOrgIndicator,
    inserted.SUOrgIndicator, deleted.DelPointSuffix, inserted.DelPointSuffix, deleted.SCRAP1, inserted.SCRAP1,
    deleted.SCRAP2, inserted.SCRAP2, deleted.SCRAP3, inserted.SCRAP3, deleted.SCRAP4, inserted.SCRAP4,
    deleted.RowHash, inserted.RowHash, deleted.Outcode, inserted.Outcode, deleted.Incode, inserted.Incode,
    deleted.AuditKey, inserted.AuditKey, deleted.Username, inserted.Username, deleted.CreatedDatetime,
    inserted.CreatedDatetime
INTO @Changes;


-- Step 3: Insert the captured changes into the log table.
DECLARE @ChangeTime DATETIME = GETDATE();
DECLARE @ExecutedBy NVARCHAR(128) = SUSER_SNAME();

INSERT INTO dbo.CSVPAFLOAD_ChangeLog (
    ChangeType, ChangeTimestamp, ExecutedBy,
    Postcode, PostTown, DependantLocality, DoubleDependantLocality, ThoroughfareDescriptor, DepThoroughfareDescriptor,
    Buildingnumber, BuildingName, SubBuildingName, POBox, DepartmentName, OrganisationName, UDPRN, PostCodeType,
    SUOrgIndicator, DelPointSuffix, SCRAP1, SCRAP2, SCRAP3, SCRAP4, RowHash, Outcode, Incode, AuditKey, Username, CreatedDatetime
)
-- Use a UNION ALL to handle all change types, including splitting UPDATEs into two rows
SELECT
    CASE ChangeType WHEN 'UPDATE' THEN 'UPDATE_OLD' ELSE ChangeType END, @ChangeTime, @ExecutedBy,
    del_Postcode, del_PostTown, del_DependantLocality, del_DoubleDependantLocality, del_ThoroughfareDescriptor,
    del_DepThoroughfareDescriptor, del_Buildingnumber, del_BuildingName, del_SubBuildingName, del_POBox,
    del_DepartmentName, del_OrganisationName, del_UDPRN, del_PostCodeType, del_SUOrgIndicator, del_DelPointSuffix,
    del_SCRAP1, del_SCRAP2, del_SCRAP3, del_SCRAP4, del_RowHash, del_Outcode, del_Incode, del_AuditKey,
    del_Username, del_CreatedDatetime
FROM @Changes WHERE ChangeType IN ('UPDATE', 'DELETE')
UNION ALL
SELECT
    CASE ChangeType WHEN 'UPDATE' THEN 'UPDATE_NEW' ELSE ChangeType END, @ChangeTime, @ExecutedBy,
    ins_Postcode, ins_PostTown, ins_DependantLocality, ins_DoubleDependantLocality, ins_ThoroughfareDescriptor,
    ins_DepThoroughfareDescriptor, ins_Buildingnumber, ins_BuildingName, ins_SubBuildingName, ins_POBox,
    ins_DepartmentName, ins_OrganisationName, ins_UDPRN, ins_PostCodeType, ins_SUOrgIndicator, ins_DelPointSuffix,
    ins_SCRAP1, ins_SCRAP2, ins_SCRAP3, ins_SCRAP4, ins_RowHash, ins_Outcode, ins_Incode, ins_AuditKey,
    ins_Username, ins_CreatedDatetime
FROM @Changes WHERE ChangeType IN ('UPDATE', 'INSERT');

PRINT 'MERGE operation simulation complete. Review the log table for changes.';
GO

