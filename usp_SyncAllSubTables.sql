-- =================================================================
-- Combined Stored Procedure to Synchronize All Sub-tables (Updated)
-- Description:
-- This version is simplified because it assumes the source data
-- from dbo.CSVPAFLOAD has already been cleansed (e.g., trimmed)
-- during the initial SSIS load process.
--
-- All TRIM() functions have been removed for better performance
-- and code clarity.
-- =================================================================

PRINT 'Creating procedure [dbo].[usp_SyncAllSubTables]...';
IF OBJECT_ID('dbo.usp_SyncAllSubTables', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_SyncAllSubTables;
GO

CREATE PROCEDURE dbo.usp_SyncAllSubTables
AS
BEGIN
    SET NOCOUNT ON;

    -- Wrap the entire process in a transaction for atomicity.
    BEGIN TRANSACTION;

    BEGIN TRY
        -- == Part 1: Synchronize [dbo].[tblRMLocality] ==
        MERGE dbo.tblRMLocality AS Target
        USING (
            SELECT
                HASHBYTES('SHA2_256', CONCAT(ISNULL(PostTown, 'NV'), '|', ISNULL(DependantLocality, 'NV'), '|', ISNULL(DoubleDependantLocality, 'NV'))) AS LocalityKey,
                PostTown, DependantLocality, DoubleDependantLocality
            FROM (
                -- No TRIM needed here as source data is already clean
                SELECT DISTINCT PostTown, DependantLocality, DoubleDependantLocality
                FROM dbo.CSVPAFLOAD -- Updated table name
            ) AS UniqueCombos
        ) AS Source ON (Target.LocalityKey = Source.LocalityKey)
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (LocalityKey, PostTown, DependantLocality, DoubleDependantLocality, Username)
            VALUES (Source.LocalityKey, Source.PostTown, Source.DependantLocality, Source.DoubleDependantLocality, SUSER_SNAME())
        WHEN NOT MATCHED BY SOURCE THEN
            DELETE;

        -- == Part 2: Synchronize [dbo].[tblRMThoroughfare] ==
        MERGE dbo.tblRMThoroughfare AS Target
        USING (
            SELECT
                HASHBYTES('SHA2_256', ISNULL(ThoroughfareDescriptor, 'NV')) AS ThoroughfareKey,
                ThoroughfareDescriptor
            FROM (
                SELECT DISTINCT ThoroughfareDescriptor FROM dbo.CSVPAFLOAD -- Updated table name
            ) AS UniqueCombos
            WHERE ThoroughfareDescriptor IS NOT NULL
        ) AS Source ON (Target.ThoroughfareKey = Source.ThoroughfareKey)
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (ThoroughfareKey, Descriptor, Username)
            VALUES (Source.ThoroughfareKey, Source.ThoroughfareDescriptor, SUSER_SNAME())
        WHEN NOT MATCHED BY SOURCE THEN
            DELETE;

        -- == Part 3: Synchronize [dbo].[tblRMThoroughfareDescriptor] ==
        MERGE dbo.tblRMThoroughfareDescriptor AS Target
        USING (
            SELECT
                HASHBYTES('SHA2_256', ISNULL(DepThoroughfareDescriptor, 'NV')) AS ThoroughfareKey,
                DepThoroughfareDescriptor
            FROM (
                SELECT DISTINCT DepThoroughfareDescriptor FROM dbo.CSVPAFLOAD -- Updated table name
            ) AS UniqueCombos
            WHERE DepThoroughfareDescriptor IS NOT NULL
        ) AS Source ON (Target.ThoroughfareKey = Source.ThoroughfareKey)
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (ThoroughfareKey, Descriptor, Username)
            VALUES (Source.ThoroughfareKey, Source.DepThoroughfareDescriptor, SUSER_SNAME())
        WHEN NOT MATCHED BY SOURCE THEN
            DELETE;

        -- == Part 4: Synchronize [dbo].[tblRMBuildingName] ==
        MERGE dbo.tblRMBuildingName AS Target
        USING (
            SELECT
                HASHBYTES('SHA2_256', ISNULL(BuildingName, 'NV')) AS BuildingKey,
                BuildingName
            FROM (
                SELECT DISTINCT BuildingName FROM dbo.CSVPAFLOAD -- Updated table name
            ) AS UniqueCombos
            WHERE BuildingName IS NOT NULL
        ) AS Source ON (Target.BuildingKey = Source.BuildingKey)
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (BuildingKey, Descriptor, Username)
            VALUES (Source.BuildingKey, Source.BuildingName, SUSER_SNAME())
        WHEN NOT MATCHED BY SOURCE THEN
            DELETE;

        -- == Part 5: Synchronize [dbo].[tblRMSubBuildingName] ==
        MERGE dbo.tblRMSubBuildingName AS Target
        USING (
            SELECT
                HASHBYTES('SHA2_256', ISNULL(SubBuildingName, 'NV')) AS SubBuildingKey,
                SubBuildingName
            FROM (
                SELECT DISTINCT SubBuildingName FROM dbo.CSVPAFLOAD -- Updated table name
            ) AS UniqueCombos
            WHERE SubBuildingName IS NOT NULL
        ) AS Source ON (Target.SubBuildingKey = Source.SubBuildingKey)
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (SubBuildingKey, Descriptor, Username)
            VALUES (Source.SubBuildingKey, Source.SubBuildingName, SUSER_SNAME())
        WHEN NOT MATCHED BY SOURCE THEN
            DELETE;

        -- If all MERGE statements succeed, commit the transaction.
        COMMIT TRANSACTION;
        PRINT 'All sub-tables synchronized successfully.';

    END TRY
    BEGIN CATCH
        -- If any error occurs, roll back the entire transaction.
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        PRINT 'An error occurred. Transaction rolled back. Check the ErrorLog table for details.';

        -- Log the detailed error information.
        INSERT INTO dbo.ErrorLog (
            UserName, ErrorNumber, ErrorSeverity, ErrorState,
            ErrorProcedure, ErrorLine, ErrorMessage
        )
        VALUES (
            SUSER_SNAME(), ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(),
            ERROR_PROCEDURE(), ERROR_LINE(), ERROR_MESSAGE()
        );

        -- Re-throw the error to notify the calling process (e.g., SSIS) of the failure.
        THROW;
    END CATCH
END
GO

PRINT '[dbo].[usp_SyncAllSubTables] has been successfully created.';
GO

