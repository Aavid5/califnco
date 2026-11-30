"use client";
import { useEffect, useState } from "react";
import { collection, onSnapshot } from "firebase/firestore";
import { db } from "../lib/firebase";

export default function Dashboard() {
  const [orders, setOrders] = useState([]);
  const [dealers, setDealers] = useState([]);
  const [service, setService] = useState([]);

  useEffect(() => {
    const subs = [
      onSnapshot(collection(db, "orders"), (s) => setOrders(s.docs.map((d) => d.data()))),
      onSnapshot(collection(db, "users"), (s) =>
        setDealers(s.docs.map((d) => d.data()).filter((u) => u.role === "dealer"))
      ),
      onSnapshot(collection(db, "serviceRequests"), (s) => setService(s.docs.map((d) => d.data()))),
    ];
    return () => subs.forEach((u) => u());
  }, []);

  const revenue = orders.filter((o) => o.status !== "cancelled").reduce((a, o) => a + (o.total || 0), 0);

  return (
    <>
      <h1>Dashboard</h1>
      <p className="sub"><span className="live"><i /> Live</span></p>
      <div className="stats">
        <div className="stat"><span>Total orders</span><b>{orders.length}</b></div>
        <div className="stat"><span>New (placed)</span><b>{orders.filter((o) => o.status === "placed").length}</b></div>
        <div className="stat"><span>Revenue</span><b>₹{revenue.toLocaleString("en-IN")}</b></div>
        <div className="stat"><span>Pending dealers</span><b>{dealers.filter((d) => d.dealerStatus === "pending").length}</b></div>
        <div className="stat"><span>Open service requests</span><b>{service.filter((s) => s.status === "open").length}</b></div>
      </div>
    </>
  );
}
