namespace Irshad_Telecom.DTO.VideoBlogDto
{
    public class ReturnVideoBlogDto
    {
        public string Title { get; set; }
        public string? Description { get; set; }
        public string YoUtubeUrl { get; set; }
        public int Id { get; set; }
        public bool isYoutube { get; set; }
        public string CreatedTime { get; set; }
    }
}
