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
    [Postcode]                  VARCHAR(20)     NULL,
    [PostTown]                  VARCHAR(100)    NULL,
    [DependantLocality]         VARCHAR(100)    NULL,
    [DoubleDependantLocality]   VARCHAR(100)    NULL,
    [ThoroughfareDescriptor]    VARCHAR(100)    NULL,
    [DepThoroughfareDescriptor] VARCHAR(100)    NULL,
    [Buildingnumber]            VARCHAR(20)     NULL,
    [BuildingName]              VARCHAR(100)    NULL,
    [SubBuildingName]           VARCHAR(100)    NULL,
    [POBox]                     VARCHAR(20)     NULL,
    [DepartmentName]            VARCHAR(100)    NULL,
    [OrganisationName]          VARCHAR(100)    NULL,
    [UDPRN]                     VARCHAR(20)     NULL,
    [PostCodeType]              VARCHAR(10)     NULL,
    [SUOrgIndicator]            VARCHAR(10)     NULL,
    [DelPointSuffix]            VARCHAR(10)     NULL,
    [SCRAP1]                    VARCHAR(255)    NULL,
    [SCRAP2]                    VARCHAR(255)    NULL,
    [SCRAP3]                    VARCHAR(255)    NULL,
    [SCRAP4]                    VARCHAR(255)    NULL,
    [RowHash]                   VARCHAR(64)     NULL,
    [Outcode]                   VARCHAR(10)     NULL,
    [Incode]                    VARCHAR(10)     NULL,
    [AuditKey]                  INT             NULL,
    [Username]                  VARCHAR(50)     NULL,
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
    [Postcode]                  VARCHAR(20)     NULL,
    [PostTown]                  VARCHAR(100)    NULL,
    [DependantLocality]         VARCHAR(100)    NULL,
    [DoubleDependantLocality]   VARCHAR(100)    NULL,
    [ThoroughfareDescriptor]    VARCHAR(100)    NULL,
    [DepThoroughfareDescriptor] VARCHAR(100)    NULL,
    [Buildingnumber]            VARCHAR(20)     NULL,
    [BuildingName]              VARCHAR(100)    NULL,
    [SubBuildingName]           VARCHAR(100)    NULL,
    [POBox]                     VARCHAR(20)     NULL,
    [DepartmentName]            VARCHAR(100)    NULL,
    [OrganisationName]          VARCHAR(100)    NULL,
    [UDPRN]                     VARCHAR(20)     NOT NULL,
    [PostCodeType]              VARCHAR(10)     NULL,
    [SUOrgIndicator]            VARCHAR(10)     NULL,
    [DelPointSuffix]            VARCHAR(10)     NULL,
    [SCRAP1]                    VARCHAR(255)    NULL,
    [SCRAP2]                    VARCHAR(255)    NULL,
    [SCRAP3]                    VARCHAR(255)    NULL,
    [SCRAP4]                    VARCHAR(255)    NULL,
    [RowHash]                   VARCHAR(64)     NULL,
    [Outcode]                   VARCHAR(10)     NULL,
    [Incode]                    VARCHAR(10)     NULL,
    [AuditKey]                  INT             NULL,
    [Username]                  VARCHAR(50)     NULL,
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
    [ChangeType]                VARCHAR(20)     NOT NULL, -- e.g., 'INSERT', 'DELETE', 'UPDATE_OLD', 'UPDATE_NEW'
    [ChangeTimestamp]           DATETIME        NOT NULL,
    [ExecutedBy]                VARCHAR(128)    NULL,
    -- All original data columns to store the full record image
    [Postcode]                  VARCHAR(20)     NULL,
    [PostTown]                  VARCHAR(100)    NULL,
    [DependantLocality]         VARCHAR(100)    NULL,
    [DoubleDependantLocality]   VARCHAR(100)    NULL,
    [ThoroughfareDescriptor]    VARCHAR(100)    NULL,
    [DepThoroughfareDescriptor] VARCHAR(100)    NULL,
    [Buildingnumber]            VARCHAR(20)     NULL,
    [BuildingName]              VARCHAR(100)    NULL,
    [SubBuildingName]           VARCHAR(100)    NULL,
    [POBox]                     VARCHAR(20)     NULL,
    [DepartmentName]            VARCHAR(100)    NULL,
    [OrganisationName]          VARCHAR(100)    NULL,
    [UDPRN]                     VARCHAR(20)     NOT NULL,
    [PostCodeType]              VARCHAR(10)     NULL,
    [SUOrgIndicator]            VARCHAR(10)     NULL,
    [DelPointSuffix]            VARCHAR(10)     NULL,
    [SCRAP1]                    VARCHAR(255)    NULL,
    [SCRAP2]                    VARCHAR(255)    NULL,
    [SCRAP3]                    VARCHAR(255)    NULL,
    [SCRAP4]                    VARCHAR(255)    NULL,
    [RowHash]                   VARCHAR(64)     NULL,
    [Outcode]                   VARCHAR(10)     NULL,
    [Incode]                    VARCHAR(10)     NULL,
    [AuditKey]                  INT             NULL,
    [Username]                  VARCHAR(50)     NULL,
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
    ChangeType VARCHAR(20),
    -- All columns from BOTH the 'deleted' and 'inserted' virtual tables
    del_Postcode VARCHAR(20), ins_Postcode VARCHAR(20),
    del_PostTown VARCHAR(100), ins_PostTown VARCHAR(100),
    del_DependantLocality VARCHAR(100), ins_DependantLocality VARCHAR(100),
    del_DoubleDependantLocality VARCHAR(100), ins_DoubleDependantLocality VARCHAR(100),
    del_ThoroughfareDescriptor VARCHAR(100), ins_ThoroughfareDescriptor VARCHAR(100),
    del_DepThoroughfareDescriptor VARCHAR(100), ins_DepThoroughfareDescriptor VARCHAR(100),
    del_Buildingnumber VARCHAR(20), ins_Buildingnumber VARCHAR(20),
    del_BuildingName VARCHAR(100), ins_BuildingName VARCHAR(100),
    del_SubBuildingName VARCHAR(100), ins_SubBuildingName VARCHAR(100),
    del_POBox VARCHAR(20), ins_POBox VARCHAR(20),
    del_DepartmentName VARCHAR(100), ins_DepartmentName VARCHAR(100),
    del_OrganisationName VARCHAR(100), ins_OrganisationName VARCHAR(100),
    del_UDPRN VARCHAR(20), ins_UDPRN VARCHAR(20),
    del_PostCodeType VARCHAR(10), ins_PostCodeType VARCHAR(10),
    del_SUOrgIndicator VARCHAR(10), ins_SUOrgIndicator VARCHAR(10),
    del_DelPointSuffix VARCHAR(10), ins_DelPointSuffix VARCHAR(10),
    del_SCRAP1 VARCHAR(255), ins_SCRAP1 VARCHAR(255),
    del_SCRAP2 VARCHAR(255), ins_SCRAP2 VARCHAR(255),
    del_SCRAP3 VARCHAR(255), ins_SCRAP3 VARCHAR(255),
    del_SCRAP4 VARCHAR(255), ins_SCRAP4 VARCHAR(255),
    del_RowHash VARCHAR(64), ins_RowHash VARCHAR(64),
    del_Outcode VARCHAR(10), ins_Outcode VARCHAR(10),
    del_Incode VARCHAR(10), ins_Incode VARCHAR(10),
    del_AuditKey INT, ins_AuditKey INT,
    del_Username VARCHAR(50), ins_Username VARCHAR(50),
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
DECLARE @ExecutedBy VARCHAR(128) = SUSER_SNAME();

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
