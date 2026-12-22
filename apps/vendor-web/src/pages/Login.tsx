import { useState } from 'react';
import { useToast } from '@/components/ui/use-toast';
import { Input } from '@/components/ui/input';
import { Button } from '@/components/ui/button';
import { sendOtp, verifyOtp } from '@/lib/api';
import { useAuth } from '@/contexts/AuthContext';
import type { ApiResponse, OtpResponse, LoginResponse } from '@/types/api';
import { motion } from 'framer-motion';

export default function Login() {
  const [mobile, setMobile] = useState('');
  const [otp, setOtp] = useState('');
  const [orderId, setOrderId] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [showOtpInput, setShowOtpInput] = useState(false);
  const { toast } = useToast();
  const { login } = useAuth();

  const handleSendOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    try {
      const response: ApiResponse<OtpResponse> = await sendOtp(`${mobile}`);
      if (response.status) {
        setOrderId(response.data.order_id);
        setShowOtpInput(true);
        toast({
          description: response.message,
        });
      } else {
        toast({
          variant: "destructive",
          description: response.message || "Failed to send OTP. Please try again.",
        });
      }
    } catch (error) {
      console.error('API Error:', error);
      toast({
        variant: "destructive",
        description: "Network error. Please check your internet connection.",
      });
    } finally {
      setIsLoading(false);
    }
  };

  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    try {
      const response: ApiResponse<LoginResponse> = await verifyOtp(mobile, otp, orderId);
      if (response.status) {
        login(response.data.token, response.data.vendor);
        toast({
          description: response.message,
        });
      } else {
        toast({
          variant: "destructive",
          description: response.message,
        });
      }
    } catch (error) {
      toast({
        variant: "destructive",
        description: "Failed to verify OTP. Please try again.",
      });
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-white p-4">
      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="w-full max-w-md space-y-8"
      >
        <div className="text-center">
          <h2 className="text-3xl font-bold tracking-tight bg-gradient-to-r from-primary to-primary/70 bg-clip-text text-transparent">
            Welcome to Dukanwalaa
          </h2>
          <p className="mt-2 text-lg font-semibold text-gray-700">
            Vendor Hub
          </p>
          <p className="mt-3 text-sm text-gray-600">
            {showOtpInput ? "Enter the OTP sent to your mobile" : "Manage your store effortlessly. Login to continue."}
          </p>
        </div>

        <div className="mt-8 bg-white p-8 rounded-lg shadow-lg space-y-6">
          {!showOtpInput ? (
            <form onSubmit={handleSendOtp} className="space-y-4">
              <div>
                <Input
                  type="tel"
                  placeholder="Enter mobile number"
                  value={mobile}
                  onChange={(e) => setMobile(e.target.value)}
                  className="w-full"
                  maxLength={10}
                  required
                />
              </div>
              <Button
                type="submit"
                className="w-full"
                disabled={isLoading || mobile.length !== 10}
              >
                {isLoading ? "Sending OTP..." : "Send OTP"}
              </Button>
            </form>
          ) : (
            <form onSubmit={handleVerifyOtp} className="space-y-4">
              <div>
                <Input
                  type="text"
                  placeholder="Enter 6-digit OTP"
                  value={otp}
                  onChange={(e) => setOtp(e.target.value)}
                  className="w-full"
                  maxLength={6}
                  required
                />
              </div>
              <Button
                type="submit"
                className="w-full"
                disabled={isLoading || otp.length !== 6}
              >
                {isLoading ? "Verifying..." : "Verify OTP"}
              </Button>
              <Button
                type="button"
                variant="link"
                className="w-full"
                onClick={() => setShowOtpInput(false)}
              >
                Change Mobile Number
              </Button>
            </form>
          )}
        </div>
      </motion.div>
    </div>
  );
}
