import React from 'react';
import PropTypes from 'prop-types';
import {
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  IconButton,
  Typography,
  Box,
  Button,
  CircularProgress
} from '@mui/material';
import { Close as CloseIcon } from '@mui/icons-material';

const ModularDialog = ({
  open,
  onClose,
  title,
  children,
  actions,
  maxWidth = 'sm',
  loading = false,
  disableActions = false,
  showCloseButton = true,
  customActions,
  contentProps,
  titleProps,
  actionsProps,
  ...dialogProps
}) => {
  return (
    <Dialog
      open={open}
      onClose={!loading ? onClose : undefined}
      maxWidth={maxWidth}
      fullWidth
      PaperProps={{
        sx: {
          borderRadius: 2,
          position: 'relative'
        }
      }}
      {...dialogProps}
    >
      {/* Title */}
      <DialogTitle 
        sx={{ 
          display: 'flex', 
          justifyContent: 'space-between', 
          alignItems: 'center',
          pb: 2,
          ...titleProps?.sx
        }}
        {...titleProps}
      >
        <Typography variant="h6" component="h2">
          {title}
        </Typography>
        {showCloseButton && (
          <IconButton
            onClick={onClose}
            disabled={loading}
            size="small"
            edge="end"
            aria-label="close"
          >
            <CloseIcon />
          </IconButton>
        )}
      </DialogTitle>

      {/* Content */}
      <DialogContent 
        sx={{ 
          pt: 2,
          pb: 3,
          position: 'relative',
          ...contentProps?.sx
        }}
        {...contentProps}
      >
        {children}
        {loading && (
          <Box
            sx={{
              position: 'absolute',
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              bgcolor: 'rgba(255, 255, 255, 0.8)',
              zIndex: 1
            }}
          >
            <CircularProgress />
          </Box>
        )}
      </DialogContent>

      {/* Actions */}
      {(actions || customActions) && (
        <DialogActions 
          sx={{ 
            px: 3, 
            py: 2,
            borderTop: 1,
            borderColor: 'divider',
            ...actionsProps?.sx
          }}
          {...actionsProps}
        >
          {customActions || (
            <>
              <Button
                onClick={onClose}
                disabled={loading || disableActions}
                variant="outlined"
              >
                Cancel
              </Button>
              {actions}
            </>
          )}
        </DialogActions>
      )}
    </Dialog>
  );
};

ModularDialog.propTypes = {
  open: PropTypes.bool.isRequired,
  onClose: PropTypes.func.isRequired,
  title: PropTypes.node.isRequired,
  children: PropTypes.node.isRequired,
  actions: PropTypes.node,
  maxWidth: PropTypes.oneOf(['xs', 'sm', 'md', 'lg', 'xl']),
  loading: PropTypes.bool,
  disableActions: PropTypes.bool,
  showCloseButton: PropTypes.bool,
  customActions: PropTypes.node,
  contentProps: PropTypes.object,
  titleProps: PropTypes.object,
  actionsProps: PropTypes.object
};

export default ModularDialog;
