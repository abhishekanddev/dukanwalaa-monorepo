import React from 'react';
import { Box } from '@mui/material';

const Container = ({ children }) => {
  return (
    <Box
      sx={{
        width: '100%',
        maxWidth: '1920px', // Maximum width for very large screens
        mx: 'auto', // Center the container
        px: 2, // Padding on the sides
        boxSizing: 'border-box', // Include padding in width calculation
        '@media (min-width: 1200px)': {
          px: 4, // Larger padding for larger screens
        },
      }}
    >
      {children}
    </Box>
  );
};

export default Container;
