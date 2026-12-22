import { Home, Package, BoxesIcon, FolderIcon, LogOut, Tag, Users, Bell } from "lucide-react";
import { useLocation, Link, useNavigate } from "react-router-dom";
import {
  Sidebar,
  SidebarContent,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
} from "@/components/ui/sidebar";
import { useAuth } from "@/contexts/AuthContext";
import { Button } from "@/components/ui/button";
import { toast } from "sonner";

const items = [
  {
    title: "Dashboard",
    icon: Home,
    path: "/",
  },
  {
    title: "Orders",
    icon: Package,
    path: "/orders",
  },
  {
    title: "Products",
    icon: BoxesIcon,
    path: "/products",
  },
  {
    title: "Categories",
    icon: FolderIcon,
    path: "/categories",
  },
  {
    title: "Coupons",
    icon: Tag,
    path: "/coupons",
  },
  {
    title: "Customers",
    icon: Users,
    path: "/customers",
  },
  {
    title: "Notifications",
    icon: Bell,
    path: "/notifications",
  },
];

export function AppSidebar() {
  const location = useLocation();
  const navigate = useNavigate();
  const { vendor, logout } = useAuth();
  
  const handleLogout = () => {
    logout();
    toast.success("Logged out successfully");
    navigate("/login");
  };

  return (
    <Sidebar>
      <SidebarContent>
        <div className="p-6">
          <img
            src={vendor?.businessLogo}
            alt={vendor?.businessName}
            className="w-12 h-12 rounded-full mx-auto mb-4"
          />
          <h2 className="text-lg font-semibold text-center">{vendor?.businessName}</h2>
        </div>
        <SidebarGroup>
          <SidebarGroupLabel>Menu</SidebarGroupLabel>
          <SidebarGroupContent>
            <SidebarMenu>
              {items.map((item) => (
                <SidebarMenuItem key={item.title}>
                  <SidebarMenuButton asChild>
                    <Link
                      to={item.path}
                      className={location.pathname === item.path ? "bg-accent" : ""}
                    >
                      <item.icon className="w-4 h-4" />
                      <span>{item.title}</span>
                    </Link>
                  </SidebarMenuButton>
                </SidebarMenuItem>
              ))}
            </SidebarMenu>
          </SidebarGroupContent>
        </SidebarGroup>
        
        <div className="mt-auto p-4">
          <Button 
            variant="outline" 
            className="w-full flex items-center justify-center gap-2"
            onClick={handleLogout}
          >
            <LogOut className="w-4 h-4" />
            Logout
          </Button>
        </div>
      </SidebarContent>
    </Sidebar>
  );
}
