"use client";
import { useEffect, useState } from "react";
import { collection, doc, onSnapshot, orderBy, query, updateDoc } from "firebase/firestore";
import { db } from "../../lib/firebase";

const STATUSES = ["open", "in_progress", "resolved", "cancelled"];

export default function ServicePage() {
  const [items, setItems] = useState(null);

  useEffect(() => {
    const q = query(collection(db, "serviceRequests"), orderBy("createdAt", "desc"));
    return onSnapshot(q, (snap) => setItems(snap.docs.map((d) => ({ id: d.id, ...d.data() }))));
  }, []);

  const setStatus = (id, status) => updateDoc(doc(db, "serviceRequests", id), { status });

  if (!items) return <div className="empty">Loading service requests...</div>;

  return (
    <>
      <h1>Service desk</h1>
      <p className="sub">{items.filter((i) => i.status === "open").length} open · {items.length} total</p>

      {items.length === 0 ? (
        <div className="empty">No service requests</div>
      ) : (
        <table>
          <thead>
            <tr><th>Customer</th><th>Type</th><th>Product</th><th>Issue</th><th>Preferred date</th><th>Address</th><th>Status</th></tr>
          </thead>
          <tbody>
            {items.map((s) => (
              <tr key={s.id}>
                <td>{s.userName}<div className="sub" style={{ margin: 0 }}>{s.userPhone}</div></td>
                <td>{s.type}</td>
                <td>{s.productName}</td>
                <td>{s.issue}</td>
                <td>{s.preferredDate?.toDate ? s.preferredDate.toDate().toLocaleDateString("en-IN") : ""}</td>
                <td>{s.address}</td>
                <td>
                  <select value={s.status} onChange={(e) => setStatus(s.id, e.target.value)}>
                    {STATUSES.map((x) => <option key={x}>{x}</option>)}
                  </select>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
