import React from 'react';
import PropTypes from 'prop-types';
import { Alert, Collapse, IconButton } from '@mui/material';
import CloseIcon from '@mui/icons-material/Close';

const ErrorAlert = ({ error, onClose }) => {
  return (
    <Collapse in={!!error}>
      <Alert
        severity="error"
        action={
          onClose && (
            <IconButton
              aria-label="close"
              color="inherit"
              size="small"
              onClick={onClose}
            >
              <CloseIcon fontSize="inherit" />
            </IconButton>
          )
        }
        sx={{ mb: 2 }}
      >
        {error}
      </Alert>
    </Collapse>
  );
};

ErrorAlert.propTypes = {
  error: PropTypes.string,
  onClose: PropTypes.func
};

export default ErrorAlert;
