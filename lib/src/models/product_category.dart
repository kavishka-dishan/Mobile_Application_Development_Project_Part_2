enum ProductCategory {
  men('Men'),
  women('Women'),
  streetwear('Streetwear'),
  shoes('Shoes'),
  slippers('Slippers');

  const ProductCategory(this.label);
  final String label;
}

enum ProductSort {
  featured('Featured'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  ratingHighToLow('Rating: High to Low');

  const ProductSort(this.label);
  final String label;
}
