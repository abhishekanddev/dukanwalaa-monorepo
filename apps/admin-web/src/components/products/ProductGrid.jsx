import React from 'react';
import PropTypes from 'prop-types';
import { 
  Grid, 
  Box, 
  Typography,
  CircularProgress,
  Fade,
  Container
} from '@mui/material';
import { useTheme } from '@mui/material/styles';
import ProductCard from './ProductCard';
import LoadingOverlay from '../common/LoadingOverlay';
import ErrorAlert from '../common/ErrorAlert';

const ProductGrid = ({
  products,
  loading,
  error,
  onEdit,
  onDelete,
  onToggleVisibility,
  onErrorClose,
  lastProductElementRef,
  onCategoryUpdate,
  page
}) => {
  const theme = useTheme();

  if (error) {
    return <ErrorAlert error={error} onClose={onErrorClose} />;
  }

  // Only show "No products" message on initial load, not during infinite scroll
  if (!products?.length && !loading && page === 1) {
    return (
      <Box sx={{ textAlign: 'center', py: 4 }}>
        <Typography variant="body1" color="text.secondary">
          No products found
        </Typography>
      </Box>
    );
  }

  return (
    <Container maxWidth="xl">
      <Grid 
        container 
        spacing={3}
        sx={{
          opacity: loading ? 0.7 : 1,
          transition: 'opacity 0.3s ease-in-out'
        }}
      >
        {products.map((product, index) => (
          <Fade 
            in={true} 
            timeout={300} 
            style={{ 
              transitionDelay: `${index * 50}ms`
            }}
            key={product.id}
          >
            <Grid 
              item 
              xs={12} 
              sm={6} 
              md={4} 
              lg={3}
              ref={index === products.length - 1 ? lastProductElementRef : null}
              sx={{
                display: 'flex',
                '& > *': {
                  width: '100%'
                }
              }}
            >
              <ProductCard
                product={product}
                onEdit={onEdit}
                onDelete={onDelete}
                onToggleVisibility={onToggleVisibility}
                onCategoryUpdate={onCategoryUpdate}
              />
            </Grid>
          </Fade>
        ))}
      </Grid>
      
      {/* Loading indicator for infinite scroll */}
      {loading && (
        <Box sx={{ display: 'flex', justifyContent: 'center', my: 4 }}>
          <CircularProgress />
        </Box>
      )}
    </Container>
  );
};

ProductGrid.propTypes = {
  products: PropTypes.arrayOf(
    PropTypes.shape({
      id: PropTypes.string.isRequired,
      name: PropTypes.string.isRequired,
      price: PropTypes.oneOfType([PropTypes.string, PropTypes.number]).isRequired,
      discountPrice: PropTypes.oneOfType([PropTypes.string, PropTypes.number]),
      mainImageUrl: PropTypes.string,
      description: PropTypes.string,
      stock: PropTypes.number.isRequired,
      isActive: PropTypes.bool,
      categoryNames: PropTypes.arrayOf(PropTypes.string)
    })
  ),
  loading: PropTypes.bool,
  error: PropTypes.string,
  onEdit: PropTypes.func.isRequired,
  onDelete: PropTypes.func.isRequired,
  onToggleVisibility: PropTypes.func.isRequired,
  onErrorClose: PropTypes.func,
  lastProductElementRef: PropTypes.func.isRequired,
  onCategoryUpdate: PropTypes.func.isRequired,
  page: PropTypes.number.isRequired
};

export default ProductGrid;
