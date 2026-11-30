"use client";
import { useEffect, useState } from "react";
import { collection, doc, onSnapshot, query, updateDoc, where } from "firebase/firestore";
import { db } from "../../lib/firebase";

export default function DealersPage() {
  const [dealers, setDealers] = useState(null);

  useEffect(() => {
    const q = query(collection(db, "users"), where("role", "==", "dealer"));
    return onSnapshot(q, (snap) => setDealers(snap.docs.map((d) => ({ id: d.id, ...d.data() }))));
  }, []);

  const setStatus = (id, dealerStatus) => updateDoc(doc(db, "users", id), { dealerStatus });

  if (!dealers) return <div className="empty">Loading dealers...</div>;
  const pending = dealers.filter((d) => d.dealerStatus === "pending").length;

  return (
    <>
      <h1>Dealers</h1>
      <p className="sub">{pending} pending approval · {dealers.length} total</p>

      {dealers.length === 0 ? (
        <div className="empty">No dealer registrations yet</div>
      ) : (
        <table>
          <thead>
            <tr><th>Name</th><th>Email</th><th>Phone</th><th>Status</th><th>Action</th></tr>
          </thead>
          <tbody>
            {dealers.map((d) => (
              <tr key={d.id}>
                <td>{d.name}</td>
                <td>{d.email}</td>
                <td>{d.phone}</td>
                <td><span className={`badge ${d.dealerStatus}`}>{d.dealerStatus}</span></td>
                <td>
                  <div className="row">
                    <button className="ok" disabled={d.dealerStatus === "approved"} onClick={() => setStatus(d.id, "approved")}>Approve</button>
                    <button className="bad" disabled={d.dealerStatus === "rejected"} onClick={() => setStatus(d.id, "rejected")}>Reject</button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
