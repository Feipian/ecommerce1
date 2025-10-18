namespace EcommerceWebAPI.Models
{
    public class ProductImage
    {
        public int Id { get; set; }
        public int ProductId { get; set; }
        public string? ImageUrl { get; set; } = string.Empty;
        public string? AltText { get; set; }
        public int SortOrder { get; set; } = 0;

        // Navigation property
        public Product Product { get; set; } = null!;
    }
}
