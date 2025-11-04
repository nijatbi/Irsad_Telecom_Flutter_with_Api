using Irshad_Telecom.Entity;

namespace Irshad_Telecom.DTO.CategoryDto
{
    public class ReturnCategory
    {
        public string Name { get; set; }
        public string? ImageUrl { get; set; }
        public string? ParentName { get; set; }
        public int Id { get; set; }
        public int? ParentId { get; set; }
        public string CreatedTime { get; set; }
        public bool IsChild { get; set; }
        public bool IsDeleted { get; set; }
        public bool IsMain { get; set; }
        public List<ReturnChildCategory>? ChildCategory { get; set; }
        public ReturnCategory()
        {
            ChildCategory = new List<ReturnChildCategory>();
        }

    }
}
