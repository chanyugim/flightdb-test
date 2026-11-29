import { useState } from "react";
import { requestApi } from "../../api/client";

export default function InquiryManager({ data, token, load, onSavingChange }) {
  const [replyText, setReplyText] = useState({});
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(null);
  const [notice, setNotice] = useState("");
  const reply = async (id) => {
    if (saving !== null) return;
    setSaving(id);
    onSavingChange(true);
    setError("");
    setNotice("");
    try {
      const current = data.find((item) => item.inquiry_id === id);
      await requestApi(`/admin/inquiries/${id}/reply`, {
        method: "PATCH",
        token,
        body: { admin_reply: replyText[id] ?? current?.admin_reply ?? "" },
      });
      setReplyText(previous => {
        const next = { ...previous };
        delete next[id];
        return next;
      });
      setNotice(`#${id} 문의의 답변을 저장했어요.`);
      await load();
    } catch (e) {
      setError(e.message);
    } finally {
      setSaving(null);
      onSavingChange(false);
    }
  };
  return (
    <section className="admin-inquiry-list" aria-label="문의 내용">
      {notice && <p role="status">{notice}</p>}
      {error && (
        <p className="error" role="alert">
          {error}
        </p>
      )}
      {data.map((q) => (
        <details className="admin-inquiry" key={q.inquiry_id}>
          <summary>
            <strong className="admin-inquiry-title">#{q.inquiry_id} {q.subject}</strong>
            <span className="admin-inquiry-member">{q.member_id ? `회원 ID: ${q.member_id}` : "비회원"}</span>
            <span className="badge">{q.reply_status}</span>
            <span className="admin-inquiry-toggle" aria-hidden="true" />
          </summary>
          <div className="admin-inquiry-body">
            <p className="admin-inquiry-author">작성자: {q.author_name}{q.reservation_no && ` · 예약번호: ${q.reservation_no}`}</p>
            <p className="admin-inquiry-content">{q.content}</p>
            <label htmlFor={`inquiry-reply-${q.inquiry_id}`}>관리자 답변</label>
            <textarea
              id={`inquiry-reply-${q.inquiry_id}`}
              placeholder="답변 내용"
              rows={4}
              maxLength={10000}
              disabled={saving !== null}
              value={replyText[q.inquiry_id] ?? q.admin_reply ?? ""}
              onChange={(e) => setReplyText((r) => ({ ...r, [q.inquiry_id]: e.target.value }))}
            />
            <button
              className="btn-primary"
              disabled={saving !== null || !(replyText[q.inquiry_id] ?? q.admin_reply ?? "").trim()}
              onClick={() => reply(q.inquiry_id)}
            >
              {saving === q.inquiry_id ? "저장 중…" : "답변 저장"}
            </button>
            </div>
        </details>
      ))}
    </section>
  );
}
