namespace Irshad_Telecom.DTO.BlogDto
{
    public class UpdateBlogDto
    {
        public int id { get; set; }
        public string title { get; set; }
        public string description { get; set; }
        public IFormFile? imageUrl { get; set; }
    }
}
