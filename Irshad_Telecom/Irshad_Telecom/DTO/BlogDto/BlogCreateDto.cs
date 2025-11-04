namespace Irshad_Telecom.DTO.BlogDto
{
    public class BlogCreateDto
    {
        public string Title { get; set; }
        public string Description { get; set; }
        public IFormFile formFile { get; set; }
    }
}
