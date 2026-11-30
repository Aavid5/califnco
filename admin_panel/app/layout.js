import "./globals.css";
import AdminShell from "../components/AdminShell";

export const metadata = {
  title: "Califnco Admin",
  description: "Orders, dealers and service desk",
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        <AdminShell>{children}</AdminShell>
      </body>
    </html>
  );
}
