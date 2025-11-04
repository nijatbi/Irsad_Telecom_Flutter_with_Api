namespace Irshad_Telecom.Entity
{
    public class Proteinİtem
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public DateTime CreatedTime { get; set; }
        public string? ImageUrl { get; set; }
        public bool IsDeleted { get; set; } 
        public DateTime? DeletedTime { get; set; }
        public int Count { get; set; } = 0;

    }
}
