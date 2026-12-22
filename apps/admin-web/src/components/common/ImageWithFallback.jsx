import React, { useState } from 'react';
import PropTypes from 'prop-types';
import { Box } from '@mui/material';
import { Image as ImageIcon } from '@mui/icons-material';

const ImageWithFallback = ({ 
  src, 
  alt, 
  width = '100%', 
  height = '100%',
  objectFit = 'cover',
  fallbackIcon = ImageIcon,
  IconProps = {},
  containerProps = {},
  imageProps = {},
  ...props 
}) => {
  const [error, setError] = useState(false);
  const FallbackIcon = fallbackIcon;

  const handleError = () => {
    setError(true);
  };

  if (!src || error) {
    return (
      <Box
        sx={{
          width,
          height,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          bgcolor: 'grey.100',
          color: 'grey.500',
          ...containerProps.sx
        }}
        {...containerProps}
      >
        <FallbackIcon 
          sx={{ 
            fontSize: typeof width === 'number' ? width * 0.5 : 24,
            opacity: 0.5,
            ...IconProps.sx
          }} 
          {...IconProps}
        />
      </Box>
    );
  }

  return (
    <Box
      sx={{
        width,
        height,
        overflow: 'hidden',
        position: 'relative',
        ...containerProps.sx
      }}
      {...containerProps}
    >
      <img
        src={src}
        alt={alt}
        onError={handleError}
        style={{ 
          width: '100%',
          height: '100%',
          objectFit,
          position: 'absolute',
          top: 0,
          left: 0,
          ...imageProps.style
        }}
        {...imageProps}
        {...props}
      />
    </Box>
  );
};

ImageWithFallback.propTypes = {
  src: PropTypes.string,
  alt: PropTypes.string.isRequired,
  width: PropTypes.oneOfType([PropTypes.string, PropTypes.number]),
  height: PropTypes.oneOfType([PropTypes.string, PropTypes.number]),
  objectFit: PropTypes.oneOf(['contain', 'cover', 'fill', 'none', 'scale-down']),
  fallbackIcon: PropTypes.elementType,
  IconProps: PropTypes.object,
  containerProps: PropTypes.object,
  imageProps: PropTypes.object
};

export default ImageWithFallback;
