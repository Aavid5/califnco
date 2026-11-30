"use client";
import { Fragment, useEffect, useState } from "react";
import { collection, doc, onSnapshot, orderBy, query, updateDoc } from "firebase/firestore";
import { db } from "../../lib/firebase";

const STATUSES = ["placed", "confirmed", "shipped", "delivered", "cancelled"];

export default function OrdersPage() {
  const [orders, setOrders] = useState(null);
  const [filter, setFilter] = useState("all");
  const [open, setOpen] = useState(null);

  // Real-time listener: a new order from the mobile app appears here with no refresh.
  useEffect(() => {
    const q = query(collection(db, "orders"), orderBy("createdAt", "desc"));
    return onSnapshot(q, (snap) => setOrders(snap.docs.map((d) => ({ id: d.id, ...d.data() }))));
  }, []);

  const setStatus = (id, status) => updateDoc(doc(db, "orders", id), { status });

  if (!orders) return <div className="empty">Loading orders...</div>;
  const shown = filter === "all" ? orders : orders.filter((o) => o.status === filter);

  return (
    <>
      <h1>Orders</h1>
      <p className="sub">
        <span className="live"><i /> Live from Firestore</span> &nbsp;·&nbsp; {orders.length} total
      </p>

      <div className="row" style={{ marginBottom: 12 }}>
        {["all", ...STATUSES].map((s) => (
          <button key={s} className={filter === s ? "primary" : ""} onClick={() => setFilter(s)}>
            {s}
          </button>
        ))}
      </div>

      {shown.length === 0 ? (
        <div className="empty">No orders</div>
      ) : (
        <table>
          <thead>
            <tr>
              <th>Order</th><th>Customer</th><th>Type</th><th>Items</th><th>Total</th><th>Payment</th><th>Date</th><th>Status</th>
            </tr>
          </thead>
          <tbody>
            {shown.map((o) => (
              <Fragment key={o.id}>
                <tr onClick={() => setOpen(open === o.id ? null : o.id)} style={{ cursor: "pointer" }}>
                  <td>#{o.id.slice(0, 6).toUpperCase()}</td>
                  <td>{o.userName}<div className="sub" style={{ margin: 0 }}>{o.userPhone}</div></td>
                  <td>{o.userRole}</td>
                  <td>{(o.items || []).length}</td>
                  <td>₹{o.total}</td>
                  <td>{o.paymentMethod}</td>
                  <td>{o.createdAt?.toDate ? o.createdAt.toDate().toLocaleString("en-IN") : "..."}</td>
                  <td onClick={(e) => e.stopPropagation()}>
                    <select value={o.status} onChange={(e) => setStatus(o.id, e.target.value)}>
                      {STATUSES.map((s) => <option key={s}>{s}</option>)}
                    </select>
                  </td>
                </tr>
                {open === o.id && (
                  <tr>
                    <td colSpan={8}>
                      {(o.items || []).map((it, i) => (
                        <div key={i}>{it.name} × {it.qty} @ ₹{it.price}</div>
                      ))}
                      <div className="sub" style={{ marginTop: 8 }}>
                        Deliver to: {o.address}
                        {o.lat && (
                          <> · <a href={`https://www.openstreetmap.org/?mlat=${o.lat}&mlon=${o.lng}#map=17/${o.lat}/${o.lng}`} target="_blank" rel="noreferrer" style={{ color: "var(--primary)" }}>view on map</a></>
                        )}
                        {o.paymentId && <> · Payment ID: {o.paymentId}</>}
                      </div>
                    </td>
                  </tr>
                )}
              </Fragment>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
