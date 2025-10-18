namespace EcommerceWebAPI.Models
{
    public class ProductAttribute
    {
        public int Id { get; set; }
        public int ProductId { get; set; }
        public string AttributeName { get; set; } = string.Empty;
        public string AttributeValue { get; set; } = string.Empty;

        // Navigation property
        public Product Product { get; set; } = null!;
    }
}
