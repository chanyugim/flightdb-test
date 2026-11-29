import { useCallback, useEffect, useRef, useState } from "react";
import { requestApi } from "../../api/client";
import FlightManager from "./FlightManager";
import ReservationList from "./ReservationList";
import "../../admin-list.css";

const emptyFilters = () => ({ keyword: "", status: "", member_id: "" });

export default function AdminPagedList({ kind, token }) {
  const flights = kind === "flights";
  const [draft, setDraft] = useState(emptyFilters);
  const [query, setQuery] = useState({ filters: emptyFilters(), page: 0, limit: 25 });
  const [result, setResult] = useState(null);
  const [busy, setBusy] = useState(true);
  const [error, setError] = useState("");
  const sequence = useRef(0);
  const current = result?.query === query ? result.data : null;

  const load = useCallback(async (signal) => {
    const version = ++sequence.current;
    setBusy(true);
    setError("");
    try {
      const params = { ...(flights ? {} : query.filters), limit: query.limit, offset: query.page * query.limit };
      const data = await requestApi(`/admin/${kind}`, { token, query: params, signal });
      if (version !== sequence.current || signal?.aborted) return;
      if (query.page > 0 && params.offset >= data.total) {
        setQuery((previous) => ({ ...previous, page: Math.max(0, Math.ceil(data.total / previous.limit) - 1) }));
        return;
      }
      setResult({ query, data });
    } catch (e) {
      if (version === sequence.current && e.name !== "AbortError") {
        setError(e.message);
        setResult(null);
      }
    } finally {
      if (version === sequence.current && !signal?.aborted) setBusy(false);
    }
  }, [kind, flights, token, query]);

  useEffect(() => {
    const controller = new AbortController();
    load(controller.signal);
    return () => { controller.abort(); sequence.current += 1; };
  }, [load]);

  const update = (key) => (e) => setDraft((value) => ({ ...value, [key]: e.target.value }));
  const apply = (e) => {
    e.preventDefault();
    setQuery((previous) => ({ ...previous, page: 0, filters: { ...draft, keyword: draft.keyword.trim(), member_id: draft.member_id.trim() } }));
  };
  const total = current?.total ?? 0;
  const pages = Math.max(1, Math.ceil(total / query.limit));
  const controls = <section className="admin-list-controls" aria-label={`${flights ? "항공편" : "예약"} 목록 조회`}>
    <h2>{flights ? "등록된 항공편" : "예약 목록"}</h2>
    {!flights && <form className="admin-list-filters" onSubmit={apply}>
      <label className="admin-list-keyword">검색어
        <input value={draft.keyword} onChange={update("keyword")} maxLength={100}
          placeholder="예약번호, 예약자 이름 또는 전화번호" />
      </label>
      <label>상태<select value={draft.status} onChange={update("status")}>
        <option value="">전체</option>
        {["확정", "취소"].map(value => <option key={value}>{value}</option>)}
      </select></label>
      <label>회원 ID<input value={draft.member_id} onChange={update("member_id")} maxLength={20} placeholder="전체 회원·비회원" /></label>
      <button className="btn-primary" disabled={busy}>검색</button>
      <button type="button" disabled={busy} onClick={() => {
        setDraft(emptyFilters()); setQuery(previous => ({ ...previous, filters: emptyFilters(), page: 0 }));
      }}>초기화</button>
    </form>}
    <div className="admin-list-meta">
      <p role="status">{busy ? "목록을 불러오고 있어요." : current ? `총 ${total.toLocaleString("ko-KR")}건 · ${total ? query.page * query.limit + 1 : 0}–${Math.min((query.page + 1) * query.limit, total)}건 표시` : "목록을 불러오지 못했어요."}</p>
      <label>페이지당 <select value={query.limit} disabled={busy} onChange={e => setQuery(previous => ({ ...previous, limit: Number(e.target.value), page: 0 }))}>
        {[25, 50, 100].map(value => <option key={value} value={value}>{value}건</option>)}
      </select></label>
    </div>
    {error && <div role="alert"><p className="error">{error}</p><button onClick={() => load()}>다시 불러오기</button></div>}
    {!busy && current && total === 0 && <p>조건에 맞는 {flights ? "항공편이" : "예약이"} 없어요.</p>}
  </section>;

  return <>
    {flights ? <FlightManager data={busy ? [] : current?.flights ?? []} token={token} load={load} listControls={controls} />
      : <>{controls}<ReservationList data={busy ? [] : current?.reservations ?? []} /></>}
    <nav className="admin-list-pagination" aria-label="목록 페이지 이동">
      <button disabled={busy || !current || query.page === 0} onClick={() => setQuery(previous => ({ ...previous, page: 0 }))}>처음</button>
      <button disabled={busy || !current || query.page === 0} onClick={() => setQuery(previous => ({ ...previous, page: previous.page - 1 }))}>이전</button>
      <span>{current ? `${query.page + 1} / ${pages} 페이지` : "—"}</span>
      <button disabled={busy || !current || query.page + 1 >= pages} onClick={() => setQuery(previous => ({ ...previous, page: previous.page + 1 }))}>다음</button>
      <button disabled={busy || !current || query.page + 1 >= pages} onClick={() => setQuery(previous => ({ ...previous, page: pages - 1 }))}>마지막</button>
    </nav>
  </>;
}
