-- =================================================================
-- SQL Script for All Sub-table Creations
-- Description: This script contains the complete CREATE TABLE statements
--              for all five sub-tables, using a stable HASHBYTES-generated key.
-- =================================================================

-- == Part 1: Locality Sub-table ==

PRINT 'Creating [dbo].[tblRMLocality]...';
IF OBJECT_ID('dbo.tblRMLocality', 'U') IS NOT NULL
    DROP TABLE dbo.tblRMLocality;
GO

CREATE TABLE dbo.tblRMLocality (
    [LocalityKey]               BINARY(32)      NOT NULL PRIMARY KEY, -- Stable HASHBYTES key
    [PostTown]                  VARCHAR(100)    NULL,
    [DependantLocality]         VARCHAR(100)    NULL,
    [DoubleDependantLocality]   VARCHAR(100)    NULL,
    [Username]                  VARCHAR(50)     NULL
);
GO
PRINT '[dbo].[tblRMLocality] table created.';
GO

-- == Part 2: Thoroughfare Sub-table ==

PRINT 'Creating [dbo].[tblRMThoroughfare]...';
IF OBJECT_ID('dbo.tblRMThoroughfare', 'U') IS NOT NULL
    DROP TABLE dbo.tblRMThoroughfare;
GO

CREATE TABLE dbo.tblRMThoroughfare (
    [ThoroughfareKey]           BINARY(32)      NOT NULL PRIMARY KEY,
    [Descriptor]                VARCHAR(100)    NULL,
    [Username]                  VARCHAR(50)     NULL
);
GO
PRINT '[dbo].[tblRMThoroughfare] table created.';
GO

-- == Part 3: Dependant Thoroughfare Sub-table ==

PRINT 'Creating [dbo].[tblRMThoroughfareDescriptor]...';
IF OBJECT_ID('dbo.tblRMThoroughfareDescriptor', 'U') IS NOT NULL
    DROP TABLE dbo.tblRMThoroughfareDescriptor;
GO

CREATE TABLE dbo.tblRMThoroughfareDescriptor (
    [ThoroughfareKey]           BINARY(32)      NOT NULL PRIMARY KEY,
    [Descriptor]                VARCHAR(100)    NULL,
    [Username]                  VARCHAR(50)     NULL
);
GO
PRINT '[dbo].[tblRMThoroughfareDescriptor] table created.';
GO


-- == Part 4: Building Name Sub-table ==

PRINT 'Creating [dbo].[tblRMBuildingName]...';
IF OBJECT_ID('dbo.tblRMBuildingName', 'U') IS NOT NULL
    DROP TABLE dbo.tblRMBuildingName;
GO

CREATE TABLE dbo.tblRMBuildingName (
    [BuildingKey]               BINARY(32)      NOT NULL PRIMARY KEY,
    [Descriptor]                VARCHAR(100)    NULL,
    [Username]                  VARCHAR(50)     NULL
);
GO
PRINT '[dbo].[tblRMBuildingName] table created.';
GO


-- == Part 5: Sub-Building Name Sub-table ==

PRINT 'Creating [dbo].[tblRMSubBuildingName]...';
IF OBJECT_ID('dbo.tblRMSubBuildingName', 'U') IS NOT NULL
    DROP TABLE dbo.tblRMSubBuildingName;
GO

CREATE TABLE dbo.tblRMSubBuildingName (
    [SubBuildingKey]            BINARY(32)      NOT NULL PRIMARY KEY,
    [Descriptor]                VARCHAR(100)    NULL,
    [Username]                  VARCHAR(50)     NULL
);
GO
PRINT '[dbo].[tblRMSubBuildingName] table created.';
GO

PRINT 'All sub-tables have been successfully created.';
GO
