using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Irshad_Telecom.Migrations
{
    public partial class ReplyCVMessageTable : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "ReplyCVMessages",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    SendTime = table.Column<DateTime>(type: "datetime2", nullable: false),
                    CVid = table.Column<int>(type: "int", nullable: false),
                    Message = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Email = table.Column<string>(type: "nvarchar(max)", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReplyCVMessages", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ReplyCVMessages_CVs_CVid",
                        column: x => x.CVid,
                        principalTable: "CVs",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_ReplyCVMessages_CVid",
                table: "ReplyCVMessages",
                column: "CVid");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "ReplyCVMessages");
        }
    }
}
