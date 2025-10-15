/*
 * Microsoft SQL Server Integration Services Script Component
 * -----------------------------------------------------------
 * Version: Data Cleansing (TRIM) at the Gate
 *
 * Description:
 * This script embodies the "Cleanse at the Gate" best practice.
 * It trims leading and trailing whitespace from all relevant string
 * columns as soon as they are read from the source file.
 *
 * This ensures that:
 * 1. The RowHash is calculated based on clean, consistent data,
 * preventing unnecessary updates due to whitespace changes.
 * 2. The data written to the staging table is already cleansed,
 * ensuring high data quality throughout the database.
 *
 * It is designed for older SSIS versions and outputs the RowHash
 * as a hexadecimal NVARCHAR string.
 */

// Step 1: Import necessary namespaces
using System;
using System.Text;                  // Required for StringBuilder
using System.Security.Cryptography; // Required for SHA256
using Microsoft.SqlServer.Dts.Pipeline.Wrapper;
using Microsoft.SqlServer.Dts.Runtime.Wrapper;

[Microsoft.SqlServer.Dts.Pipeline.SSISScriptComponentEntryPointAttribute]
public class ScriptMain : UserComponent
{
    // Performance Optimization: Declare objects at the class level
    private SHA256 sha256Hasher;
    private string executedByUser;

    /// <summary>
    /// Initializes resources once before processing any rows.
    /// </summary>
    public override void PreExecute()
    {
        base.PreExecute();
        sha256Hasher = SHA256.Create();

        // Read the SSIS system variable for the username
        if (this.Variables.Contains("UserName"))
        {
            this.executedByUser = this.Variables.UserName.ToString();
        }
        else
        {
            this.executedByUser = "Unknown"; // Fallback value
        }
    }

    /// <summary>
    /// Cleans up resources after all rows have been processed.
    /// </summary>
    public override void PostExecute()
    {
        base.PostExecute();
        sha256Hasher?.Dispose();
    }

    /// <summary>
    /// This is the core processing method, called for every row.
    /// </summary>
    public override void Input0_ProcessInputRow(Input0Buffer Row)
    {
        var builder = new StringBuilder();

        // === Part 1: Append CLEANED data for hash calculation ===
        // We use .Trim() here to ensure the hash is consistent regardless of whitespace.

        if (Row.Postcode_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.Postcode.Trim()); } builder.Append("|");
        if (Row.PostTown_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.PostTown.Trim()); } builder.Append("|");
        if (Row.DependantLocality_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DependantLocality.Trim()); } builder.Append("|");
        if (Row.DoubleDependantLocality_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DoubleDependantLocality.Trim()); } builder.Append("|");
        if (Row.ThoroughfareDescriptor_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.ThoroughfareDescriptor.Trim()); } builder.Append("|");
        if (Row.DepThoroughfareDescriptor_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DepThoroughfareDescriptor.Trim()); } builder.Append("|");
        if (Row.Buildingnumber_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.Buildingnumber.Trim()); } builder.Append("|");
        if (Row.BuildingName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.BuildingName.Trim()); } builder.Append("|");
        if (Row.SubBuildingName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SubBuildingName.Trim()); } builder.Append("|");
        if (Row.POBox_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.POBox.Trim()); } builder.Append("|");
        if (Row.DepartmentName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DepartmentName.Trim()); } builder.Append("|");
        if (Row.OrganisationName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.OrganisationName.Trim()); } builder.Append("|");
        if (Row.UDPRN_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.UDPRN.Trim()); } builder.Append("|");
        if (Row.PostCodeType_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.PostCodeType.Trim()); } builder.Append("|");
        if (Row.SUOrgIndicator_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SUOrgIndicator.Trim()); } builder.Append("|");
        if (Row.DelPointSuffix_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DelPointSuffix.Trim()); } builder.Append("|");
        if (Row.SCRAP1_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP1.Trim()); } builder.Append("|");
        if (Row.SCRAP2_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP2.Trim()); } builder.Append("|");
        if (Row.SCRAP3_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP3.Trim()); } builder.Append("|");
        if (Row.SCRAP4_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP4.Trim()); } builder.Append("|");


        // Create a new row in the output buffer for the downstream component.
        PAFDataWithHashBuffer.AddRow();

        // === Part 2: Copy CLEANED data from input buffer to the new output buffer row ===
        // We use .Trim() again here to ensure the data stored in the database is clean.
        
        if (!Row.Postcode_IsNull) PAFDataWithHashBuffer.Postcode = Row.Postcode.Trim();
        if (!Row.PostTown_IsNull) PAFDataWithHashBuffer.PostTown = Row.PostTown.Trim();
        if (!Row.DependantLocality_IsNull) PAFDataWithHashBuffer.DependantLocality = Row.DependantLocality.Trim();
        if (!Row.DoubleDependantLocality_IsNull) PAFDataWithHashBuffer.DoubleDependantLocality = Row.DoubleDependantLocality.Trim();
        if (!Row.ThoroughfareDescriptor_IsNull) PAFDataWithHashBuffer.ThoroughfareDescriptor = Row.ThoroughfareDescriptor.Trim();
        if (!Row.DepThoroughfareDescriptor_IsNull) PAFDataWithHashBuffer.DepThoroughfareDescriptor = Row.DepThoroughfareDescriptor.Trim();
        if (!Row.Buildingnumber_IsNull) PAFDataWithHashBuffer.Buildingnumber = Row.Buildingnumber.Trim();
        if (!Row.BuildingName_IsNull) PAFDataWithHashBuffer.BuildingName = Row.BuildingName.Trim();
        if (!Row.SubBuildingName_IsNull) PAFDataWithHashBuffer.SubBuildingName = Row.SubBuildingName.Trim();
        if (!Row.POBox_IsNull) PAFDataWithHashBuffer.POBox = Row.POBox.Trim();
        if (!Row.DepartmentName_IsNull) PAFDataWithHashBuffer.DepartmentName = Row.DepartmentName.Trim();
        if (!Row.OrganisationName_IsNull) PAFDataWithHashBuffer.OrganisationName = Row.OrganisationName.Trim();
        if (!Row.UDPRN_IsNull) PAFDataWithHashBuffer.UDPRN = Row.UDPRN.Trim();
        if (!Row.PostCodeType_IsNull) PAFDataWithHashBuffer.PostCodeType = Row.PostCodeType.Trim();
        if (!Row.SUOrgIndicator_IsNull) PAFDataWithHashBuffer.SUOrgIndicator = Row.SUOrgIndicator.Trim();
        if (!Row.DelPointSuffix_IsNull) PAFDataWithHashBuffer.DelPointSuffix = Row.DelPointSuffix.Trim();
        if (!Row.SCRAP1_IsNull) PAFDataWithHashBuffer.SCRAP1 = Row.SCRAP1.Trim();
        if (!Row.SCRAP2_IsNull) PAFDataWithHashBuffer.SCRAP2 = Row.SCRAP2.Trim();
        if (!Row.SCRAP3_IsNull) PAFDataWithHashBuffer.SCRAP3 = Row.SCRAP3.Trim();
        if (!Row.SCRAP4_IsNull) PAFDataWithHashBuffer.SCRAP4 = Row.SCRAP4.Trim();
        
        // === Part 3: Populate the new audit and calculated columns ===

        // Split Postcode into Outcode and Incode using the CLEANED postcode value
        if (!Row.Postcode_IsNull)
        {
            string postcode = Row.Postcode.Trim();
            int spaceIndex = postcode.LastIndexOf(' ');

            if (spaceIndex > 0 && spaceIndex < postcode.Length - 1)
            {
                PAFDataWithHashBuffer.Outcode = postcode.Substring(0, spaceIndex);
                PAFDataWithHashBuffer.Incode = postcode.Substring(spaceIndex + 1);
            }
            else
            {
                PAFDataWithHashBuffer.Outcode = postcode;
                PAFDataWithHashBuffer.Incode_IsNull = true;
            }
        }
        else
        {
            PAFDataWithHashBuffer.Outcode_IsNull = true;
            PAFDataWithHashBuffer.Incode_IsNull = true;
        }

        // Add audit information
        PAFDataWithHashBuffer.Username = this.executedByUser;
        PAFDataWithHashBuffer.CreatedDatetime = DateTime.Now;

        // === Part 4: Calculate and assign the RowHash as a Hexadecimal String ===
        if (builder.Length > 0)
        {
            byte[] inputBytes = Encoding.UTF8.GetBytes(builder.ToString());
            byte[] hashBytes = sha256Hasher.ComputeHash(inputBytes);

            string hashString = BitConverter.ToString(hashBytes).Replace("-", "");

            PAFDataWithHashBuffer.RowHash = hashString;
        }
    }
}
