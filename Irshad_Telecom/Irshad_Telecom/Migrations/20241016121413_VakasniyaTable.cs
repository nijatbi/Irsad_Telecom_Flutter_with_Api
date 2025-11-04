using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Irshad_Telecom.Migrations
{
    public partial class VakasniyaTable : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Vakansiyas",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Title = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    Description = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    CreatedTime = table.Column<DateTime>(type: "datetime2", nullable: false),
                    UpdatedTime = table.Column<DateTime>(type: "datetime2", nullable: true),
                    DeletedTime = table.Column<DateTime>(type: "datetime2", nullable: true),
                    isDeleted = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Vakansiyas", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "VakansiyaUps",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Name = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    isDeleted = table.Column<bool>(type: "bit", nullable: false),
                    VakansiyaId = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_VakansiyaUps", x => x.Id);
                    table.ForeignKey(
                        name: "FK_VakansiyaUps_Vakansiyas_VakansiyaId",
                        column: x => x.VakansiyaId,
                        principalTable: "Vakansiyas",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "VakansiyaDowns",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Value = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    isStrong = table.Column<bool>(type: "bit", nullable: false),
                    UpId = table.Column<int>(type: "int", nullable: false),
                    isDeleted = table.Column<bool>(type: "bit", nullable: false),
                    VakansiyaUpId = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_VakansiyaDowns", x => x.Id);
                    table.ForeignKey(
                        name: "FK_VakansiyaDowns_VakansiyaUps_VakansiyaUpId",
                        column: x => x.VakansiyaUpId,
                        principalTable: "VakansiyaUps",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_VakansiyaDowns_VakansiyaUpId",
                table: "VakansiyaDowns",
                column: "VakansiyaUpId");

            migrationBuilder.CreateIndex(
                name: "IX_VakansiyaUps_VakansiyaId",
                table: "VakansiyaUps",
                column: "VakansiyaId");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "VakansiyaDowns");

            migrationBuilder.DropTable(
                name: "VakansiyaUps");

            migrationBuilder.DropTable(
                name: "Vakansiyas");
        }
    }
}
