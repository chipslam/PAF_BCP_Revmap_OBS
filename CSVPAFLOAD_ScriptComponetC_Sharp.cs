/*
 * Microsoft SQL Server Integration Services Script Component
 * -----------------------------------------------------------
 * Version: NVARCHAR Hash Output (for Legacy SSIS Compatibility)
 *
 * Description:
 * This script is adapted for OLDER versions of SSIS and is designed
 * to output the RowHash as a hexadecimal string (NVARCHAR) instead
 * of raw bytes. This avoids compatibility issues with older SSIS versions.
 *
 * Functionality:
 * 1. Receives all incoming rows from the upstream component.
 * 2. Concatenates all specified column values into a single string.
 * 3. Calculates the SHA256 hash, which results in a byte array.
 * 4. Converts the byte array into a 64-character hexadecimal string.
 * 5. Populates new output columns for the hash string and other audit fields.
 * 6. Creates a new row in the output buffer and copies all data.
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

        // === Append all columns for hash calculation (explicitly by name) ===

        if (Row.Postcode_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.Postcode); } builder.Append("|");
        if (Row.PostTown_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.PostTown); } builder.Append("|");
        if (Row.DependantLocality_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DependantLocality); } builder.Append("|");
        if (Row.DoubleDependantLocality_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DoubleDependantLocality); } builder.Append("|");
        if (Row.ThoroughfareDescriptor_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.ThoroughfareDescriptor); } builder.Append("|");
        if (Row.DepThoroughfareDescriptor_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DepThoroughfareDescriptor); } builder.Append("|");
        if (Row.Buildingnumber_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.Buildingnumber); } builder.Append("|");
        if (Row.BuildingName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.BuildingName); } builder.Append("|");
        if (Row.SubBuildingName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SubBuildingName); } builder.Append("|");
        if (Row.POBox_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.POBox); } builder.Append("|");
        if (Row.DepartmentName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DepartmentName); } builder.Append("|");
        if (Row.OrganisationName_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.OrganisationName); } builder.Append("|");
        if (Row.UDPRN_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.UDPRN); } builder.Append("|");
        if (Row.PostCodeType_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.PostCodeType); } builder.Append("|");
        if (Row.SUOrgIndicator_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SUOrgIndicator); } builder.Append("|");
        if (Row.DelPointSuffix_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.DelPointSuffix); } builder.Append("|");
        if (Row.SCRAP1_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP1); } builder.Append("|");
        if (Row.SCRAP2_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP2); } builder.Append("|");
        if (Row.SCRAP3_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP3); } builder.Append("|");
        if (Row.SCRAP4_IsNull) { builder.Append("[NULL]"); } else { builder.Append(Row.SCRAP4); } builder.Append("|");

        // Create a new row in the output buffer for the downstream component.
        PAFDataWithHashBuffer.AddRow();

        // === Copy original data from input buffer to the new output buffer row ===
        
        if (!Row.Postcode_IsNull) PAFDataWithHashBuffer.Postcode = Row.Postcode;
        if (!Row.PostTown_IsNull) PAFDataWithHashBuffer.PostTown = Row.PostTown;
        if (!Row.DependantLocality_IsNull) PAFDataWithHashBuffer.DependantLocality = Row.DependantLocality;
        if (!Row.DoubleDependantLocality_IsNull) PAFDataWithHashBuffer.DoubleDependantLocality = Row.DoubleDependantLocality;
        if (!Row.ThoroughfareDescriptor_IsNull) PAFDataWithHashBuffer.ThoroughfareDescriptor = Row.ThoroughfareDescriptor;
        if (!Row.DepThoroughfareDescriptor_IsNull) PAFDataWithHashBuffer.DepThoroughfareDescriptor = Row.DepThoroughfareDescriptor;
        if (!Row.Buildingnumber_IsNull) PAFDataWithHashBuffer.Buildingnumber = Row.Buildingnumber;
        if (!Row.BuildingName_IsNull) PAFDataWithHashBuffer.BuildingName = Row.BuildingName;
        if (!Row.SubBuildingName_IsNull) PAFDataWithHashBuffer.SubBuildingName = Row.SubBuildingName;
        if (!Row.POBox_IsNull) PAFDataWithHashBuffer.POBox = Row.POBox;
        if (!Row.DepartmentName_IsNull) PAFDataWithHashBuffer.DepartmentName = Row.DepartmentName;
        if (!Row.OrganisationName_IsNull) PAFDataWithHashBuffer.OrganisationName = Row.OrganisationName;
        if (!Row.UDPRN_IsNull) PAFDataWithHashBuffer.UDPRN = Row.UDPRN;
        if (!Row.PostCodeType_IsNull) PAFDataWithHashBuffer.PostCodeType = Row.PostCodeType;
        if (!Row.SUOrgIndicator_IsNull) PAFDataWithHashBuffer.SUOrgIndicator = Row.SUOrgIndicator;
        if (!Row.DelPointSuffix_IsNull) PAFDataWithHashBuffer.DelPointSuffix = Row.DelPointSuffix;
        if (!Row.SCRAP1_IsNull) PAFDataWithHashBuffer.SCRAP1 = Row.SCRAP1;
        if (!Row.SCRAP2_IsNull) PAFDataWithHashBuffer.SCRAP2 = Row.SCRAP2;
        if (!Row.SCRAP3_IsNull) PAFDataWithHashBuffer.SCRAP3 = Row.SCRAP3;
        if (!Row.SCRAP4_IsNull) PAFDataWithHashBuffer.SCRAP4 = Row.SCRAP4;
        
        // === Populate the new audit and calculated columns ===

        // Split Postcode into Outcode and Incode
        if (!Row.Postcode_IsNull)
        {
            string postcode = Row.Postcode.Trim();
            int spaceIndex = postcode.LastIndexOf(' '); // Use LastIndexOf for robustness

            if (spaceIndex > 0 && spaceIndex < postcode.Length - 1)
            {
                PAFDataWithHashBuffer.Outcode = postcode.Substring(0, spaceIndex);
                PAFDataWithHashBuffer.Incode = postcode.Substring(spaceIndex + 1);
            }
            else
            {
                PAFDataWithHashBuffer.Outcode = postcode; // If no space, it's all Outcode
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

        // === Calculate and assign the RowHash as a Hexadecimal String ===
        if (builder.Length > 0)
        {
            byte[] inputBytes = Encoding.UTF8.GetBytes(builder.ToString());
            byte[] hashBytes = sha256Hasher.ComputeHash(inputBytes);

            // *** THE KEY CHANGE IS HERE ***
            // Convert the byte array into a 64-character hexadecimal string.
            string hashString = BitConverter.ToString(hashBytes).Replace("-", "");

            // Assign the resulting string to the output column.
            PAFDataWithHashBuffer.RowHash = hashString;
        }
    }
}
