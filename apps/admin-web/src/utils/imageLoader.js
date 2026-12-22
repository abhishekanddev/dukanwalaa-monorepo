export const loadImage = (src, alt) => {
  const img = new Image();
  img.src = src;
  img.alt = alt;

  img.onerror = () => {
    img.src = '/path/to/placeholder/image.png'; // Path to your placeholder image
  };

  return img;
};
