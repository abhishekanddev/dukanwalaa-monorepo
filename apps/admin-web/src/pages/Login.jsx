import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { 
  Card, 
  CardContent, 
  TextField, 
  Button, 
  Typography, 
  Box,
  CircularProgress,
  Alert
} from '@mui/material';
import authService from '../services/auth.service';
import logo from '../assets/logo.svg'; // Adjust the path as necessary

const Login = () => {
  const navigate = useNavigate();
  const [phoneNumber, setPhoneNumber] = useState('');
  const [otp, setOtp] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [otpSent, setOtpSent] = useState(false);
  const [orderId, setOrderId] = useState('');

  const handleSendOTP = async (e) => {
    e.preventDefault();
    
    try {
      if (!phoneNumber || phoneNumber.length !== 10) {
        setError('Please enter a valid 10-digit phone number');
        return;
      }

      setLoading(true);
      setError('');
      
      const response = await authService.sendOTP(phoneNumber);
      
      if (response.success) {
        setSuccess('OTP sent successfully! Please check your phone.');
        setOtpSent(true);
        setOrderId(response.orderId);
      }
    } catch (err) {
      setError(err.message || 'Failed to send OTP. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyOTP = async (e) => {
    e.preventDefault();

    try {
      if (!otp || otp.length !== 6) {
        setError('Please enter a valid 6-digit OTP');
        return;
      }

      setLoading(true);
      setError('');
      
      const response = await authService.verifyOTP(otp);
      
      if (response.success) {
        setSuccess('Login successful! Redirecting...');
        setTimeout(() => {
          navigate('/');
        }, 1000);
      }
    } catch (err) {
      setError(err.message || 'Failed to verify OTP. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleChangeNumber = () => {
    setOtpSent(false);
    setOtp('');
    setError('');
    setSuccess('');
    setOrderId('');
    setPhoneNumber('');
  };

  return (
    <Box 
      sx={{ 
        minHeight: '100vh',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: '#f5f5f5',
        padding: '0 16px'
      }}
    >
      <Box sx={{ textAlign: 'center', mb: 2 }}>
        <img src={logo} alt="Dukanwalaa Logo" style={{ width: '150px' }} /> {/* Logo */}
      </Box>
      <Card sx={{ width: '100%', maxWidth: 400, mx: 2 }}>
        <CardContent>
          <Typography variant="h5" component="h1" gutterBottom align="center">
            Login to Dukanwalaa
          </Typography>
          
          {error && (
            <Alert 
              severity="error" 
              sx={{ mb: 2 }}
              onClose={() => setError('')}
            >
              {error}
            </Alert>
          )}

          {success && (
            <Alert 
              severity="success" 
              sx={{ mb: 2 }}
              onClose={() => setSuccess('')}
            >
              {success}
            </Alert>
          )}

          {!otpSent ? (
            <form onSubmit={handleSendOTP}>
              <TextField
                label="Phone Number"
                variant="outlined"
                fullWidth
                value={phoneNumber}
                onChange={(e) => {
                  const value = e.target.value.replace(/\D/g, '');
                  if (value.length <= 10) {
                    setPhoneNumber(value);
                  }
                }}
                margin="normal"
                type="tel"
                disabled={loading}
                required
                inputProps={{
                  maxLength: 10,
                  pattern: '[0-9]*'
                }}
                helperText="Enter 10 digit mobile number"
                error={!!error}
              />
              <Button
                type="submit"
                variant="contained"
                fullWidth
                disabled={loading || phoneNumber.length !== 10}
                sx={{ mt: 2 }}
              >
                {loading ? <CircularProgress size={24} /> : 'Send OTP'}
              </Button>
            </form>
          ) : (
            <form onSubmit={handleVerifyOTP}>
              <TextField
                label="Enter OTP"
                variant="outlined"
                fullWidth
                value={otp}
                onChange={(e) => {
                  const value = e.target.value.replace(/\D/g, '');
                  if (value.length <= 6) {
                    setOtp(value);
                  }
                }}
                margin="normal"
                type="text"
                disabled={loading}
                required
                inputProps={{
                  maxLength: 6,
                  pattern: '[0-9]*'
                }}
                helperText="Enter 6 digit OTP"
                error={!!error}
              />
              <Button
                type="submit"
                variant="contained"
                fullWidth
                disabled={loading || otp.length !== 6}
                sx={{ mt: 2 }}
              >
                {loading ? <CircularProgress size={24} /> : 'Verify OTP'}
              </Button>
              <Button
                variant="text"
                fullWidth
                disabled={loading}
                onClick={handleChangeNumber}
                sx={{ mt: 1 }}
              >
                Change Phone Number
              </Button>
            </form>
          )}
        </CardContent>
      </Card>
    </Box>
  );
};

export default Login;
