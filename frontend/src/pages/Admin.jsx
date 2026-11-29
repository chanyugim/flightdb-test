import { useCallback, useEffect, useRef, useState } from "react";
import { requestApi } from "../api/client";
import { useAuth } from "../context/AuthContext";
import LoadingFlight from "../components/LoadingFlight";
import PromotionManager from "../components/PromotionManager";
import AdminPagedList from "../components/admin/AdminPagedList";
import AdminInquiryList from "../components/admin/AdminInquiryList";
import AdminSummary from "../components/admin/AdminSummary";

const TABS = {
  요약: { path: "/admin/summary", Component: AdminSummary },
  항공편: { kind: "flights" },
  예약: { kind: "reservations" },
  문의: { kind: "inquiries" },
  프로모션: { path: "/admin/promotions" },
};

export default function Admin() {
  const { token } = useAuth();
  const [tab, setTab] = useState("요약");
  const [loaded, setLoaded] = useState(null);
  const [error, setError] = useState("");
  const sequence = useRef(0);
  const data = loaded?.tab === tab ? loaded.data : null;
  const { Component, kind } = TABS[tab];
  const load = useCallback(
    async (signal) => {
      if (TABS[tab].kind) return;
      const version = ++sequence.current;
      setError("");
      try {
        const { path, query, field } = TABS[tab];
        const result = await requestApi(path, { query, token, signal });
        if (version === sequence.current && !signal?.aborted)
          setLoaded({ tab, data: field ? result[field] : result });
      } catch (e) {
        if (e.name !== "AbortError" && version === sequence.current) setError(e.message);
      }
    },
    [tab, token],
  );
  useEffect(() => {
    const controller = new AbortController();
    load(controller.signal);
    return () => controller.abort();
  }, [load]);
  return (
    <div className="container page">
      <h1>관리자</h1>
      <div className="tabs">
        {Object.keys(TABS).map((name) => (
          <button key={name} className={name === tab ? "active" : undefined} onClick={() => setTab(name)}>
            {name}
          </button>
        ))}
      </div>
      {kind === "inquiries" ? <AdminInquiryList token={token} />
        : kind && <AdminPagedList key={kind} kind={kind} token={token} />}
      {!kind && error && (
        <p className="error" role="alert">
          {error}
        </p>
      )}
      {!kind && !data && !error && <LoadingFlight label="관리 정보를 불러오고 있어요" />}
      {!kind && data &&
        (Component ? (
          <Component key={tab} data={data} token={token} load={load} />
        ) : (
          <PromotionManager promotions={data} token={token} reload={load} />
        ))}
    </div>
  );
}
