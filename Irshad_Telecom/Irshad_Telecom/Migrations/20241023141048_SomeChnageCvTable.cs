using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Irshad_Telecom.Migrations
{
    public partial class SomeChnageCvTable : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_ComputerEducation_CVs_CvId",
                table: "ComputerEducation");

            migrationBuilder.DropPrimaryKey(
                name: "PK_ComputerEducation",
                table: "ComputerEducation");

            migrationBuilder.RenameTable(
                name: "ComputerEducation",
                newName: "ComputerEducations");

            migrationBuilder.RenameIndex(
                name: "IX_ComputerEducation_CvId",
                table: "ComputerEducations",
                newName: "IX_ComputerEducations_CvId");

            migrationBuilder.AddPrimaryKey(
                name: "PK_ComputerEducations",
                table: "ComputerEducations",
                column: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_ComputerEducations_CVs_CvId",
                table: "ComputerEducations",
                column: "CvId",
                principalTable: "CVs",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_ComputerEducations_CVs_CvId",
                table: "ComputerEducations");

            migrationBuilder.DropPrimaryKey(
                name: "PK_ComputerEducations",
                table: "ComputerEducations");

            migrationBuilder.RenameTable(
                name: "ComputerEducations",
                newName: "ComputerEducation");

            migrationBuilder.RenameIndex(
                name: "IX_ComputerEducations_CvId",
                table: "ComputerEducation",
                newName: "IX_ComputerEducation_CvId");

            migrationBuilder.AddPrimaryKey(
                name: "PK_ComputerEducation",
                table: "ComputerEducation",
                column: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_ComputerEducation_CVs_CvId",
                table: "ComputerEducation",
                column: "CvId",
                principalTable: "CVs",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }
    }
}
