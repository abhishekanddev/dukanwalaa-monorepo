import React from 'react';
import PropTypes from 'prop-types';
import { Box, CircularProgress, Typography } from '@mui/material';

const LoadingOverlay = ({ message = 'Loading...' }) => {
  return (
    <Box
      sx={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'center',
        minHeight: 200,
        gap: 2
      }}
    >
      <CircularProgress />
      <Typography color="text.secondary" variant="body2">
        {message}
      </Typography>
    </Box>
  );
};

LoadingOverlay.propTypes = {
  message: PropTypes.string
};

export default LoadingOverlay;
