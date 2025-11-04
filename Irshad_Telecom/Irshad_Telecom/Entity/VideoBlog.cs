namespace Irshad_Telecom.Entity
{
    public class VideoBlog:BaseEntity
    {
     public string Title { get; set; }
        public string? Description { get; set; }
        public string YoUtubeUrl { get; set; }
        public bool isYoutube { get; set; } 
    }
}
