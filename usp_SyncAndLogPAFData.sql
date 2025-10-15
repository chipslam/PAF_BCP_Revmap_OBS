-- =================================================================
-- Stored Procedure: dbo.usp_SyncAndLogPAFData (Version with Error Handling)
-- Description:
-- This procedure encapsulates the MERGE logic and now includes
-- robust error handling and transaction management. If any part of
-- the MERGE fails, the entire operation is rolled back, and a
-- detailed error record is logged to the dbo.ErrorLog table.
-- =================================================================

-- Drop the procedure if it already exists to allow for recreation.
IF OBJECT_ID('dbo.usp_SyncAndLogPAFData', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_SyncAndLogPAFData;
GO

CREATE PROCEDURE dbo.usp_SyncAndLogPAFData
AS
BEGIN
    SET NOCOUNT ON;

    -- Start a transaction to ensure the entire MERGE and logging is an all-or-nothing operation.
    BEGIN TRANSACTION;

    BEGIN TRY
        -- Step 1: Declare a temporary in-memory table to capture all changes from the MERGE statement.
        DECLARE @Changes TABLE(
            ChangeType NVARCHAR(20),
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

        -- Step 2: Perform the main MERGE operation.
        MERGE dbo.CSVPAFLOAD AS Target
        USING stg.CSVPAFLOAD AS Source
        ON (Target.UDPRN = Source.UDPRN)
        -- Action 1: Update
        WHEN MATCHED AND Target.RowHash <> Source.RowHash THEN
            UPDATE SET Target.Postcode=Source.Postcode, Target.PostTown=Source.PostTown, Target.DependantLocality=Source.DependantLocality, Target.DoubleDependantLocality=Source.DoubleDependantLocality, Target.ThoroughfareDescriptor=Source.ThoroughfareDescriptor, Target.DepThoroughfareDescriptor=Source.DepThoroughfareDescriptor, Target.Buildingnumber=Source.Buildingnumber, Target.BuildingName=Source.BuildingName, Target.SubBuildingName=Source.SubBuildingName, Target.POBox=Source.POBox, Target.DepartmentName=Source.DepartmentName, Target.OrganisationName=Source.OrganisationName, Target.PostCodeType=Source.PostCodeType, Target.SUOrgIndicator=Source.SUOrgIndicator, Target.DelPointSuffix=Source.DelPointSuffix, Target.SCRAP1=Source.SCRAP1, Target.SCRAP2=Source.SCRAP2, Target.SCRAP3=Source.SCRAP3, Target.SCRAP4=Source.SCRAP4, Target.RowHash=Source.RowHash, Target.Outcode=Source.Outcode, Target.Incode=Source.Incode, Target.AuditKey=Source.AuditKey, Target.Username=Source.Username, Target.CreatedDatetime=Source.CreatedDatetime
        -- Action 2: Insert
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (Postcode, PostTown, DependantLocality, DoubleDependantLocality, ThoroughfareDescriptor, DepThoroughfareDescriptor, Buildingnumber, BuildingName, SubBuildingName, POBox, DepartmentName, OrganisationName, UDPRN, PostCodeType, SUOrgIndicator, DelPointSuffix, SCRAP1, SCRAP2, SCRAP3, SCRAP4, RowHash, Outcode, Incode, AuditKey, Username, CreatedDatetime)
            VALUES (Source.Postcode, Source.PostTown, Source.DependantLocality, Source.DoubleDependantLocality, Source.ThoroughfareDescriptor, Source.DepThoroughfareDescriptor, Source.Buildingnumber, Source.BuildingName, Source.SubBuildingName, Source.POBox, Source.DepartmentName, Source.OrganisationName, Source.UDPRN, Source.PostCodeType, Source.SUOrgIndicator, Source.DelPointSuffix, Source.SCRAP1, Source.SCRAP2, Source.SCRAP3, Source.SCRAP4, Source.RowHash, Source.Outcode, Source.Incode, Source.AuditKey, Source.Username, Source.CreatedDatetime)
        -- Action 3: Delete
        WHEN NOT MATCHED BY SOURCE THEN
            DELETE
        -- The OUTPUT clause captures all changes.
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


        -- Step 3: Insert the captured changes into the permanent log table.
        DECLARE @ChangeTime DATETIME = GETDATE();
        DECLARE @ExecutedBy NVARCHAR(128) = SUSER_SNAME();

        INSERT INTO dbo.CSVPAFLOAD_ChangeLog (
            ChangeType, ChangeTimestamp, ExecutedBy,
            Postcode, PostTown, DependantLocality, DoubleDependantLocality, ThoroughfareDescriptor, DepThoroughfareDescriptor,
            Buildingnumber, BuildingName, SubBuildingName, POBox, DepartmentName, OrganisationName, UDPRN, PostCodeType,
            SUOrgIndicator, DelPointSuffix, SCRAP1, SCRAP2, SCRAP3, SCRAP4, RowHash, Outcode, Incode, AuditKey, Username, CreatedDatetime
        )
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

        -- If everything was successful, commit the transaction.
        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        -- If an error occurs, this block will execute.

        -- First, check if there is an active transaction. If so, roll it back.
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Then, insert the detailed error information into the log table.
        INSERT INTO dbo.ErrorLog (
            UserName,
            ErrorNumber,
            ErrorSeverity,
            ErrorState,
            ErrorProcedure,
            ErrorLine,
            ErrorMessage
        )
        VALUES (
            SUSER_SNAME(),
            ERROR_NUMBER(),
            ERROR_SEVERITY(),
            ERROR_STATE(),
            ERROR_PROCEDURE(),
            ERROR_LINE(),
            ERROR_MESSAGE()
        );

        -- Finally, re-throw the error so that the calling application (like SSIS)
        -- knows that the procedure has failed.
        THROW;

    END CATCH
END
GO

PRINT 'Stored Procedure "dbo.usp_SyncAndLogPAFData" with error handling created successfully.';
GO

