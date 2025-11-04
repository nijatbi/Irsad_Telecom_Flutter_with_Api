using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Irshad_Telecom.DAL
{
    public class AppDBContext : IdentityDbContext<AppUser>
    {
        public AppDBContext(DbContextOptions options) : base(options)
        {
        }
        public DbSet<Offer> Offers { get; set; }
        public DbSet<Contact> Contacts{ get; set; }
        public DbSet<Kampaniya> Kampaniyas { get; set; }
        public DbSet<Policy> Policies { get; set; }
        public DbSet<Brand> Brands { get; set; }
        public DbSet<ReplyContact> ReplyContacts { get; set; }
        public DbSet<City> Citys { get; set; }
        public DbSet<Tienda> Tiendas { get; set; }
        public DbSet<Category>  Categories { get; set; }
        public DbSet<Blog> Blogs { get; set; }
        public DbSet<Vakansiya> Vakansiyas { get; set; }
        public DbSet<VakansiyaDown> VakansiyaDowns { get; set; }
        public DbSet<VakansiyaUp> VakansiyaUps { get; set; }
        public DbSet<CV> CVs { get; set; }  
        public DbSet<Education> Educations { get; set; }
        public DbSet<WorkPraktica> WorkPrakticas { get; set; }
        public DbSet<ComputerEducation> ComputerEducations { get; set; }
        public DbSet<ReplyCVMessage> ReplyCVMessages { get; set; }  
        public DbSet<AnswerHeader> AnswerHeaders { get; set; }
        public DbSet<Answer> Answers { get; set; }
        public DbSet<ProductImage> ProductImages { get; set; }
        public DbSet<Product > Products { get; set; }
        public DbSet<ProductFeature> ProductFeatures { get; set; }
        public DbSet<ProductComment> ProductComments { get; set; }
        public DbSet<ProductNotificiation> ProductNotificiations { get; set; }
        public DbSet<VideoBlog> VideoBlogs { get; set; }    
        public DbSet<Cart> Carts { get; set; }
        public DbSet<OrderMobile> OrderMobiles { get; set; }
        public DbSet<Proteinİtem> Proteins { get; set; }
        public DbSet<ProteinUser> ProteinUsers { get; set; }
        public DbSet<MobileFavourite> MobileFavourites { get; set; }    
        public DbSet<MobileFavouriteProduct> MobileFavouriteProducts { get; set; }
        public DbSet<MobileBasket> MobileBaskets { get; set; }
        public DbSet<MobileBasketProduct> MobileBasketProducts { get; set; }
        public override int SaveChanges()
        {
            var datas=ChangeTracker.Entries<BaseEntity>().ToList();
            foreach (var data in datas)
            {
                switch (data.State)
                {
                   
                    case EntityState.Deleted:
                        data.Entity.isDeleted= true;
                        data.Entity.DeletedTime = Convert.ToDateTime(DateTime.Now.ToString("dddd, dd MMMM yyyy"));
                        break;
                    case EntityState.Modified:
                        data.Entity.UpdatedTime= Convert.ToDateTime(DateTime.Now.ToString("dddd, dd MMMM yyyy"));
                        break;
                    case EntityState.Added:
                        data.Entity.isDeleted = false;
                        data.Entity.CreatedTime= Convert.ToDateTime(DateTime.Now.ToString("dddd, dd MMMM yyyy"));
                        break;
                    default:
                        break;
                }
            }
            return base.SaveChanges();
        }
        protected override void OnModelCreating(ModelBuilder builder)
        {
            builder.ApplyConfigurationsFromAssembly(this.GetType().Assembly);
            base.OnModelCreating(builder);
        }
    }
}
