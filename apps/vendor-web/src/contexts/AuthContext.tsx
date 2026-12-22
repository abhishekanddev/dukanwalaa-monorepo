
import React, { createContext, useContext, useState, useEffect } from 'react';
import { VendorProfile } from '@/types/api';

interface AuthContextType {
  isAuthenticated: boolean;
  vendor: VendorProfile | null;
  token: string | null;
  login: (token: string, vendorData: VendorProfile) => void;
  logout: () => void;
}

const defaultContextValue: AuthContextType = {
  isAuthenticated: false,
  vendor: null,
  token: null,
  login: () => {},
  logout: () => {},
};

const AuthContext = createContext<AuthContextType>(defaultContextValue);

export const useAuth = () => useContext(AuthContext);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [vendor, setVendor] = useState<VendorProfile | null>(null);
  const [token, setToken] = useState<string | null>(null);

  useEffect(() => {
    const storedToken = localStorage.getItem('token');
    const storedVendor = localStorage.getItem('vendor');
    
    if (storedToken && storedVendor) {
      setToken(storedToken);
      setVendor(JSON.parse(storedVendor));
      setIsAuthenticated(true);
    }
  }, []);

  const login = (newToken: string, vendorData: VendorProfile) => {
    localStorage.setItem('token', newToken);
    localStorage.setItem('vendor', JSON.stringify(vendorData));
    localStorage.setItem('vendorId', vendorData.id); // Store vendor ID separately for easy access
    setToken(newToken);
    setVendor(vendorData);
    setIsAuthenticated(true);
  };

  const logout = () => {
    localStorage.removeItem('token');
    localStorage.removeItem('vendor');
    localStorage.removeItem('vendorId');
    setToken(null);
    setVendor(null);
    setIsAuthenticated(false);
  };

  return (
    <AuthContext.Provider value={{ isAuthenticated, vendor, token, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
}
