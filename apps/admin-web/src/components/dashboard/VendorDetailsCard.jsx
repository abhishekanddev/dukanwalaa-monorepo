import React from 'react';
import {
  Card,
  CardContent,
  Typography,
  Grid,
  Box,
  Divider,
  useTheme,
  useMediaQuery,
  IconButton,
  Tooltip
} from '@mui/material';
import {
  Person as PersonIcon,
  Phone as PhoneIcon,
  Business as BusinessIcon,
  LocationOn as LocationIcon,
  Edit as EditIcon
} from '@mui/icons-material';

const VendorDetailsCard = ({ vendorData, onEdit }) => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));

  const detailItems = [
    {
      icon: PersonIcon,
      label: 'Vendor Name',
      value: vendorData?.name || 'Not provided',
    },
    {
      icon: PhoneIcon,
      label: 'Contact Number',
      value: vendorData?.mobile || 'Not provided',
    },
    {
      icon: BusinessIcon,
      label: 'Business Name',
      value: vendorData?.businessName || 'Not provided',
    },
    {
      icon: BusinessIcon,
      label: 'Business FSSAI',
      value: vendorData?.businessName || 'Not provided',
    },
    {
      icon: LocationIcon,
      label: 'Business Address',
      value: vendorData?.businessAddress || 'Not provided',
    },
    {
      icon: LocationIcon,
      label: 'Business Pin Code',
      value: vendorData?.businessPinCode || 'Not provided',
    },
  ];

  return (
    <Card 
      sx={{ 
        mb: 3,
        background: `linear-gradient(145deg, ${theme.palette.background.paper} 0%, ${theme.palette.primary.light}15 100%)`,
      }}
    >
      <CardContent>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
          <Typography variant="h6" component="h2">
            Vendor Details
          </Typography>
          {/* {onEdit && (
            <Tooltip title="Edit Details">
              <IconButton onClick={onEdit} size="small" color="primary">
                <EditIcon />
              </IconButton>
            </Tooltip>
          )} */}
        </Box>
        <Divider sx={{ mb: 2 }} />
        <Grid container spacing={2}>
          {detailItems.map((item, index) => (
            <Grid item xs={12} sm={6} key={item.label}>
              <Box sx={{ 
                display: 'flex', 
                alignItems: 'flex-start',
                gap: 1,
                p: 1,
                borderRadius: 1,
                '&:hover': {
                  bgcolor: 'rgba(0, 0, 0, 0.02)'
                }
              }}>
                <item.icon color="primary" sx={{ mt: 0.5 }} />
                <Box>
                  <Typography variant="caption" color="text.secondary" display="block">
                    {item.label}
                  </Typography>
                  <Typography variant="body1">
                    {item.value}
                  </Typography>
                </Box>
              </Box>
              {!isMobile && index % 2 === 0 && (
                <Divider orientation="vertical" flexItem sx={{ position: 'absolute', right: 0, top: 8, bottom: 8 }} />
              )}
              {index < detailItems.length - (isMobile ? 1 : 2) && (
                <Divider sx={{ mt: 1 }} />
              )}
            </Grid>
          ))}
        </Grid>
        {vendorData?.deliveryRadius && (
          <Box sx={{ mt: 2 }}>
            <Typography variant="caption" color="text.secondary" display="block">
              Delivery Settings
            </Typography>
            <Grid container spacing={2} sx={{ mt: 0.5 }}>
              <Grid item xs={12} sm={6}>
                <Typography variant="body2">
                  Status: {vendorData.status}
                </Typography>
              </Grid>
              <Grid item xs={12} sm={6}>
                <Typography variant="body2">
                  Delivery Radius: {vendorData.deliveryRadius*.001} km
                </Typography>
              </Grid>
              <Grid item xs={12} sm={6}>
                <Typography variant="body2">
                  Minimum Order: ₹{vendorData.minOrderSizeAmount || 0}
                </Typography>
              </Grid>
            </Grid>
          </Box>
        )}
      </CardContent>
    </Card>
  );
};

export default VendorDetailsCard;
