import React from 'react';
import PropTypes from 'prop-types';
import {
  Typography,
  Grid,
  Box,
  Stack,
  Divider,
  useTheme,
  useMediaQuery
} from '@mui/material';
import {
  Person as PersonIcon,
  Phone as PhoneIcon,
  Business as BusinessIcon,
  LocationOn as LocationIcon,
  LocalShipping as LocalShippingIcon,
  AttachMoney as AttachMoneyIcon
} from '@mui/icons-material';
import ModularDialog from '../common/ModularDialog';

const DetailItem = ({ icon: Icon, label, value }) => (
  <Box sx={{ 
    display: 'flex', 
    alignItems: 'flex-start',
    gap: 1.5,
    p: 1,
    borderRadius: 1,
    '&:hover': {
      bgcolor: 'action.hover'
    }
  }}>
    <Icon color="primary" sx={{ mt: 0.5 }} />
    <Box>
      <Typography variant="caption" color="text.secondary" display="block">
        {label}
      </Typography>
      <Typography variant="body2">
        {value}
      </Typography>
    </Box>
  </Box>
);

const VendorDetailsDialog = ({ open, onClose, vendorData }) => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));

  const businessDetails = [
    {
      icon: PersonIcon,
      label: 'Vendor Name',
      value: vendorData?.name || 'Not provided'
    },
    {
      icon: PhoneIcon,
      label: 'Contact Number',
      value: vendorData?.mobile || 'Not provided'
    },
    {
      icon: BusinessIcon,
      label: 'Business Name',
      value: vendorData?.businessName || 'Not provided'
    },
    {
      icon: BusinessIcon,
      label: 'Business FSSAI',
      value: vendorData?.businessFssai || 'Not provided'
    }
  ];

  const locationDetails = [
    {
      icon: LocationIcon,
      label: 'Business Address',
      value: vendorData?.businessAddress || 'Not provided'
    },
    {
      icon: LocationIcon,
      label: 'Business Pin Code',
      value: vendorData?.businessPinCode || 'Not provided'
    }
  ];

  const deliveryDetails = [
    {
      icon: LocalShippingIcon,
      label: 'Delivery Radius',
      value: vendorData?.deliveryRadius ? `${(vendorData.deliveryRadius * 0.001).toFixed(1)} km` : 'Not set'
    },
    {
      icon: AttachMoneyIcon,
      label: 'Minimum Order',
      value: vendorData?.minOrderSizeAmount ? `₹${vendorData.minOrderSizeAmount}` : 'Not set'
    }
  ];

  return (
    <ModularDialog
      open={open}
      onClose={onClose}
      title="Vendor Details"
      maxWidth="md"
      contentProps={{
        sx: { px: 3 }
      }}
    >
      <Stack spacing={3}>
        {/* Business Details */}
        <Box>
          <Typography variant="subtitle2" color="primary" gutterBottom>
            Business Information
          </Typography>
          <Grid container spacing={2}>
            {businessDetails.map((detail) => (
              <Grid item xs={12} sm={6} key={detail.label}>
                <DetailItem {...detail} />
              </Grid>
            ))}
          </Grid>
        </Box>

        <Divider />

        {/* Location Details */}
        <Box>
          <Typography variant="subtitle2" color="primary" gutterBottom>
            Location Information
          </Typography>
          <Grid container spacing={2}>
            {locationDetails.map((detail) => (
              <Grid item xs={12} key={detail.label}>
                <DetailItem {...detail} />
              </Grid>
            ))}
          </Grid>
        </Box>

        <Divider />

        {/* Delivery Settings */}
        <Box>
          <Typography variant="subtitle2" color="primary" gutterBottom>
            Delivery Settings
          </Typography>
          <Grid container spacing={2}>
            {deliveryDetails.map((detail) => (
              <Grid item xs={12} sm={6} key={detail.label}>
                <DetailItem {...detail} />
              </Grid>
            ))}
            <Grid item xs={12}>
              <DetailItem
                icon={BusinessIcon}
                label="Business Status"
                value={vendorData?.status || 'Not set'}
              />
            </Grid>
          </Grid>
        </Box>
      </Stack>
    </ModularDialog>
  );
};

VendorDetailsDialog.propTypes = {
  open: PropTypes.bool.isRequired,
  onClose: PropTypes.func.isRequired,
  vendorData: PropTypes.shape({
    name: PropTypes.string,
    mobile: PropTypes.string,
    businessName: PropTypes.string,
    businessFssai: PropTypes.string,
    businessAddress: PropTypes.string,
    businessPinCode: PropTypes.oneOfType([PropTypes.string, PropTypes.number]),
    deliveryRadius: PropTypes.number,
    minOrderSizeAmount: PropTypes.number,
    status: PropTypes.string
  })
};

export default VendorDetailsDialog;
