enum HotelSort { recommended, priceLowToHigh, priceHighToLow }

String sortLabel(HotelSort sort) {
  if (sort == HotelSort.priceLowToHigh) return 'Price: low to high';
  if (sort == HotelSort.priceHighToLow) return 'Price: high to low';
  return 'Recommended';
}
