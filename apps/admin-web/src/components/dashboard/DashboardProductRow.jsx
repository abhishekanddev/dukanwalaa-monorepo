import { Avatar, Box, Stack, Typography, IconButton } from '@mui/material';
import DeleteIcon from '@mui/icons-material/Delete';
import PropTypes from 'prop-types';

const DashboardProductRow = ({ 
  product, 
  isSelected = false, 
  onSelect, 
  onRemove 
}) => {
  const isInteractive = !!onSelect || !!onRemove;

  return (
    <Box
      role={isInteractive ? "button" : undefined}
      tabIndex={isInteractive ? 0 : undefined}
      sx={{ 
        cursor: isInteractive ? 'pointer' : 'default',
        bgcolor: isSelected ? 'action.selected' : 'background.paper',
        '&:hover': isInteractive ? {
          bgcolor: 'action.hover'
        } : undefined,
        py: 2,
        px: 2,
        borderBottom: 1,
        borderColor: 'divider',
        '&:focus-visible': isInteractive ? {
          outline: '2px solid',
          outlineColor: 'primary.main',
          outlineOffset: '-2px'
        } : undefined
      }}
      onClick={onSelect}
      onKeyDown={onSelect ? (e) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault();
          onSelect();
        }
      } : undefined}
    >
      <Stack direction="row" spacing={1} alignItems="center" justifyContent="space-between">
        <Avatar 
          src={product.mainImageUrl || ''}
          alt={product.name}
          variant="rounded"
          sx={{ 
            width: 120, 
            height: 120,
            fontSize: '1.75rem',
            bgcolor: `hsl(${product.name.split('').reduce((acc, char) => acc + char.charCodeAt(0), 0) % 360}, 70%, 50%)`,
            '& img': {
              objectFit: 'cover'
            },
            mr: 2
          }}
        >
          {product.name.charAt(0).toUpperCase()}
        </Avatar>
        <Box sx={{ flexGrow: 1, minWidth: 0 }}>
          <Typography variant="body2" noWrap>{product.name}</Typography>
          <Stack direction="row" spacing={1} alignItems="center">
            {product.discountPrice ? (
              <>
                <Typography variant="caption" color="error" component="span">
                  ₹{product.discountPrice}
                </Typography>
                <Typography 
                  variant="caption" 
                  color="text.secondary" 
                  component="span"
                  sx={{ textDecoration: 'line-through' }}
                >
                  ₹{product.price}
                </Typography>
              </>
            ) : (
              <Typography variant="caption" color="text.secondary" component="span">
                ₹{product.price}
              </Typography>
            )}
            <Typography variant="caption" color="text.secondary" component="span">
              • {product.unit}
            </Typography>
          </Stack>
        </Box>
        {onRemove && (
          <IconButton
            aria-label={`Remove ${product.name}`}
            onClick={(e) => {
              e.stopPropagation();
              onRemove();
            }}
            sx={{ 
              opacity: isSelected ? 0.7 : 0,
              transition: 'opacity 0.2s',
              '&:focus': {
                opacity: 0.7
              }
            }}
            size="small"
          >
            <DeleteIcon fontSize="small" />
          </IconButton>
        )}
      </Stack>
    </Box>
  );
};

DashboardProductRow.propTypes = {
  product: PropTypes.shape({
    id: PropTypes.string.isRequired,
    name: PropTypes.string.isRequired,
    price: PropTypes.oneOfType([
      PropTypes.string,
      PropTypes.number
    ]).isRequired,
    discountPrice: PropTypes.oneOfType([
      PropTypes.string,
      PropTypes.number
    ]),
    unit: PropTypes.string.isRequired,
    mainImageUrl: PropTypes.string,
  }).isRequired,
  isSelected: PropTypes.bool,
  onSelect: PropTypes.func,
  onRemove: PropTypes.func,
};

export default DashboardProductRow;
