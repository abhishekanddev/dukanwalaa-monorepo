// Products.jsx
import React from 'react';
import { Box, Grid, Paper, Typography, Button, Table, TableBody, TableCell, TableContainer, TableHead, TableRow } from '@mui/material';

const products = [
  { id: 1, name: 'Product A', category: 'Category 1', price: '$20', stock: 100 },
  { id: 2, name: 'Product B', category: 'Category 2', price: '$35', stock: 50 },
  { id: 3, name: 'Product C', category: 'Category 3', price: '$25', stock: 200 },
];

function Products() {
  return (
    <Box sx={{ padding: '2rem' }}>
      <Typography variant="h4" gutterBottom>
        Products Management
      </Typography>

      <Box sx={{ marginBottom: '1.5rem', textAlign: 'right' }}>
        <Button variant="contained" color="primary">Add New Product</Button>
      </Box>

      <TableContainer component={Paper}>
        <Table>
          <TableHead>
            <TableRow>
              <TableCell>ID</TableCell>
              <TableCell>Name</TableCell>
              <TableCell>Category</TableCell>
              <TableCell>Price</TableCell>
              <TableCell>Stock</TableCell>
              <TableCell>Actions</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {products.map((product) => (
              <TableRow key={product.id}>
                <TableCell>{product.id}</TableCell>
                <TableCell>{product.name}</TableCell>
                <TableCell>{product.category}</TableCell>
                <TableCell>{product.price}</TableCell>
                <TableCell>{product.stock}</TableCell>
                <TableCell>
                  <Button variant="outlined" color="primary" size="small" sx={{ marginRight: '0.5rem' }}>
                    Edit
                  </Button>
                  <Button variant="outlined" color="secondary" size="small">
                    Delete
                  </Button>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </TableContainer>
    </Box>
  );
}

export default Products;
