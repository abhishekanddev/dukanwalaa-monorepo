import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { AppBar, Toolbar, Typography, Button, IconButton, Box, Tooltip, Drawer, List, ListItem, ListItemText, ListItemIcon } from '@mui/material';
import { ExitToApp as LogoutIcon, Person as PersonIcon, Menu as MenuIcon, Home as HomeIcon, ListAlt as OrdersIcon, Store as ProductsIcon } from '@mui/icons-material';
import authService from '../services/auth.service';
import VendorDetailsDialog from './dashboard/VendorDetailsDialog';

const Layout = ({ children }) => {
  const vendorData = authService.getVendorData();
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [vendorDetailsOpen, setVendorDetailsOpen] = useState(false);

  const handleLogout = () => {
    authService.logout();
  };

  const toggleDrawer = (open) => () => {
    setDrawerOpen(open);
  };

  const drawer = (
    <Box sx={{ width: 250 }} role="presentation" onClick={toggleDrawer(false)} onKeyDown={toggleDrawer(false)}>
      <List>
        <ListItem button component={Link} to="/">
          <ListItemIcon><HomeIcon /></ListItemIcon>
          <ListItemText primary="Overview" />
        </ListItem>
        <ListItem button component={Link} to="/new-orders">
          <ListItemIcon><OrdersIcon /></ListItemIcon>
          <ListItemText primary="Orders" />
        </ListItem>
        <ListItem button component={Link} to="/products">
          <ListItemIcon><ProductsIcon /></ListItemIcon>
          <ListItemText primary="Products" />
        </ListItem>
      </List>
    </Box>
  );

  return (
    <Box sx={{ display: 'flex', minHeight: '100vh', bgcolor: '#f5f5f5' }}>
      <AppBar position="fixed" sx={{ zIndex: (theme) => theme.zIndex.drawer + 1, boxShadow: 2 }}>
        <Toolbar>
          <IconButton edge="start" color="inherit" aria-label="menu" sx={{ mr: 2 }} onClick={toggleDrawer(true)}>
            <MenuIcon />
          </IconButton>
          <Typography variant="h6" sx={{ flexGrow: 1 }}>
            Dukanwalaa Admin
          </Typography>
          <Box sx={{ display: { xs: 'none', md: 'flex' }, alignItems: 'center', gap: 2 }}>
            <Button color="inherit" component={Link} to="/">Overview</Button>
            <Button color="inherit" component={Link} to="/new-orders">Orders</Button>
            <Button color="inherit" component={Link} to="/products">Products</Button>
          </Box>
          <Box sx={{ ml: 2, display: 'flex', alignItems: 'center', gap: 1 }}>
            <Tooltip title="View Vendor Details">
              <IconButton 
                color="inherit" 
                size="small"
                onClick={() => setVendorDetailsOpen(true)}
              >
                <PersonIcon />
              </IconButton>
            </Tooltip>
            <Tooltip title="Logout">
              <IconButton color="inherit" onClick={handleLogout} size="small">
                <LogoutIcon />
              </IconButton>
            </Tooltip>
          </Box>
        </Toolbar>
      </AppBar>

      <Drawer anchor="left" open={drawerOpen} onClose={toggleDrawer(false)}>
        {drawer}
      </Drawer>

      <Box component="main" sx={{ flexGrow: 1, minWidth: 0, display: 'flex', flexDirection: 'column', pt: '64px' }}>
        <Box sx={{ flexGrow: 1, width: '100%', maxWidth: '100%', margin: '0 auto', p: 2, boxSizing: 'border-box', '@media (min-width: 1200px)': { maxWidth: '1920px', p: 3 } }}>
          {children}
        </Box>
      </Box>

      <VendorDetailsDialog
        open={vendorDetailsOpen}
        onClose={() => setVendorDetailsOpen(false)}
        vendorData={vendorData}
      />
    </Box>
  );
};

export default Layout;
