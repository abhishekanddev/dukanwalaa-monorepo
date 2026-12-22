import { Box, Stack } from '@mui/material';
import PropTypes from 'prop-types';
import DashboardProductRow from './DashboardProductRow';

const DashboardProductList = ({ 
  productList, 
  selectedProducts = [], 
  handleProductSelect, 
  handleRemoveProduct 
}) => {
  return (
    <Box sx={{ 
      maxHeight: '60vh', 
      overflowY: 'auto',
      '&::-webkit-scrollbar': {
        width: '8px',
      },
      '&::-webkit-scrollbar-track': {
        backgroundColor: 'action.hover',
        borderRadius: 1,
      },
      '&::-webkit-scrollbar-thumb': {
        backgroundColor: 'action.selected',
        borderRadius: 1,
      }
    }}>
      <Stack spacing={1}>
        {productList.map((product) => (
          <DashboardProductRow
            key={product.id}
            product={product}
            isSelected={selectedProducts.some(p => p.id === product.id)}
            onSelect={handleProductSelect ? () => handleProductSelect(product.id) : undefined}
            onRemove={handleRemoveProduct ? () => handleRemoveProduct(product.id) : undefined}
          />
        ))}
      </Stack>
    </Box>
  );
};

DashboardProductList.propTypes = {
  productList: PropTypes.arrayOf(
    PropTypes.shape({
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
    })
  ).isRequired,
  selectedProducts: PropTypes.arrayOf(
    PropTypes.shape({
      id: PropTypes.string.isRequired,
    })
  ),
  handleProductSelect: PropTypes.func,
  handleRemoveProduct: PropTypes.func,
};

export default DashboardProductList;
