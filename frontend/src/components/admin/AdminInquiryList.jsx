import { useCallback, useEffect, useRef, useState } from "react";
import { requestApi } from "../../api/client";
import InquiryManager from "./InquiryManager";
import "../../admin-list.css";

export default function AdminInquiryList({ token }) {
  const [query, setQuery] = useState({ status: "", page: 0, limit: 25 });
  const [result, setResult] = useState(null);
  const [busy, setBusy] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const sequence = useRef(0);
  const current = result?.query === query ? result.items : null;

  const load = useCallback(async (signal) => {
    const version = ++sequence.current;
    setBusy(true);
    setError("");
    try {
      // 전체 건수 없이 다음 페이지 유무를 확인하기 위해 한 건 더 조회함.
      const items = await requestApi("/admin/inquiries", {
        token, signal,
        query: { reply_status: query.status, limit: query.limit + 1, offset: query.page * query.limit },
      });
      if (version !== sequence.current || signal?.aborted) return;
      if (query.page > 0 && items.length === 0) {
        setQuery(previous => ({ ...previous, page: previous.page - 1 }));
        return;
      }
      setResult({ query, items });
    } catch (e) {
      if (version === sequence.current && e.name !== "AbortError") {
        setError(e.message);
        setResult(null);
      }
    } finally {
      if (version === sequence.current && !signal?.aborted) setBusy(false);
    }
  }, [query, token]);

  useEffect(() => {
    const controller = new AbortController();
    load(controller.signal);
    return () => { controller.abort(); sequence.current += 1; };
  }, [load]);

  const count = Math.min(current?.length ?? 0, query.limit);
  const disabled = busy || saving;
  return <>
    <section className="admin-list-controls" aria-label="문의 목록 조회">
      <h2>문의 목록</h2>
      <div className="admin-list-filters">
        <label>답변 상태
          <select value={query.status} disabled={disabled} onChange={e =>
            setQuery(previous => ({ ...previous, status: e.target.value, page: 0 }))}>
            <option value="">전체</option>
            <option value="답변대기">답변대기</option>
            <option value="답변완료">답변완료</option>
          </select>
        </label>
      </div>
      <div className="admin-list-meta">
        <p role="status">{busy ? "목록을 불러오고 있어요." : current
          ? count ? `${query.page * query.limit + 1}–${query.page * query.limit + count}건 표시` : "조건에 맞는 문의가 없어요."
          : "목록을 불러오지 못했어요."}</p>
        <label>페이지당 <select value={query.limit} disabled={disabled} onChange={e =>
          setQuery(previous => ({ ...previous, limit: Number(e.target.value), page: 0 }))}>
          {[25, 50, 100].map(value => <option key={value} value={value}>{value}건</option>)}
        </select></label>
      </div>
      {error && <div role="alert"><p className="error">{error}</p><button disabled={disabled} onClick={() => load()}>다시 불러오기</button></div>}
    </section>
    <InquiryManager data={busy ? [] : current?.slice(0, query.limit) ?? []}
      token={token} load={load} onSavingChange={setSaving} />
    <nav className="admin-list-pagination" aria-label="문의 목록 페이지 이동">
      <button disabled={disabled || !current || query.page === 0} onClick={() => setQuery(previous => ({ ...previous, page: 0 }))}>처음</button>
      <button disabled={disabled || !current || query.page === 0} onClick={() => setQuery(previous => ({ ...previous, page: previous.page - 1 }))}>이전</button>
      <span>{current ? `${query.page + 1} 페이지` : "—"}</span>
      <button disabled={disabled || !current || current.length <= query.limit} onClick={() => setQuery(previous => ({ ...previous, page: previous.page + 1 }))}>다음</button>
    </nav>
  </>;
}
