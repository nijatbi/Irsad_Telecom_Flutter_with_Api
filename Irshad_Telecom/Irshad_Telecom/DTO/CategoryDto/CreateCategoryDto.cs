namespace Irshad_Telecom.DTO.CategoryDto
{
    public class CreateCategoryDto
    {
        public string Name { get; set; }
        public bool IsMain { get; set; }
        public int? ParentId { get; set; }
        public bool? IsChild { get; set; }
        public IFormFile? imageUrl { get; set; }

    }
}
