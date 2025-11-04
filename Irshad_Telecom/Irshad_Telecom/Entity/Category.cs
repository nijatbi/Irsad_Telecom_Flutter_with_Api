namespace Irshad_Telecom.Entity
{
    public class Category:BaseEntity
    {
        public Category? Parent{ get; set; }
        public string Name { get; set; }    
        public string? ImageUrl { get; set; }
        public int? ParentId { get; set; }
        public bool IsMain { get; set; }    
        public bool IsChild { get; set; }
        public List<Product >? Products { get; set; }
        public List<Category>? ChildCategories { get; set; }
        public Category()
        {
            Products = new List<Product>();
             ChildCategories = new List<Category>();
        }

    }

}
