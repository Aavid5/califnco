"use client";
import { useEffect, useState } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { onAuthStateChanged, signInWithEmailAndPassword, signOut } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import { auth, db } from "../lib/firebase";

const links = [
  { href: "/", label: "Dashboard" },
  { href: "/orders", label: "Orders" },
  { href: "/dealers", label: "Dealers" },
  { href: "/service", label: "Service desk" },
];

export default function AdminShell({ children }) {
  const [state, setState] = useState("loading"); // loading | out | denied | in
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const pathname = usePathname();

  useEffect(() => {
    return onAuthStateChanged(auth, async (user) => {
      if (!user) return setState("out");
      try {
        const snap = await getDoc(doc(db, "users", user.uid));
        setState(snap.exists() && snap.data().role === "admin" ? "in" : "denied");
            } catch (e) {
        console.error(e);
        setError(e.message);
        setState("denied");
      }
    });
  }, []);

  async function login(e) {
    e.preventDefault();
    setError("");
    try {
      await signInWithEmailAndPassword(auth, email, password);
    } catch (err) {
      setError(err.message);
    }
  }

  if (state === "loading") return <div className="empty">Loading...</div>;

  if (state === "out" || state === "denied") {
    return (
      <form className="login" onSubmit={login}>
        <h1>Califnco Admin</h1>
        <p className="sub">Sign in with an admin account.</p>
        {state === "denied" && (
          <div className="err">
            This account is not an admin. Set role = "admin" on its users document in Firestore.
            <div style={{ marginTop: 8 }}>
              <button type="button" onClick={() => signOut(auth)}>Sign out</button>
            </div>
          </div>
        )}
        <input placeholder="Email" type="email" value={email} onChange={(e) => setEmail(e.target.value)} />
        <input placeholder="Password" type="password" value={password} onChange={(e) => setPassword(e.target.value)} />
        {error && <div className="err">{error}</div>}
        <button className="primary" type="submit">Sign in</button>
      </form>
    );
  }

  return (
    <div className="shell">
      <nav className="sidebar">
        <h2>Califnco Admin</h2>
        {links.map((l) => (
          <Link key={l.href} href={l.href} className={pathname === l.href ? "active" : ""}>
            {l.label}
          </Link>
        ))}
        <button onClick={() => signOut(auth)}>Sign out</button>
      </nav>
      <main className="main">{children}</main>
    </div>
  );
}
