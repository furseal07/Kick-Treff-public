<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   ADM-CS-INQUIRY-ANSWER · cs/adminInquiryAnswerForm.jsp
   관리자 문의 답변 작성/수정 페이지

   URL 예시:
     /admin/inquiryAnswerForm.do?inquiry_num=1

   처리 URL:
     /admin/inquiryAnswer.do

   기대 request attribute:
     inquiry : InquiryVO

   기존 VO 호환 필드:
     inquiry.inquiry_num
     inquiry.user_num
     inquiry.title
     inquiry.content
     inquiry.answer
     inquiry.status       : 1=답변대기, 2=답변완료, 3=삭제/숨김
     inquiry.created_at
     inquiry.answered_at
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="관리자 문의 답변" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="adm-inquiry" />
<c:set var="pageCss"    value="admin-inquiry-answer.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="isCompleted" value="${not empty inquiry and (inquiry.status == 2 or inquiry.status eq '2')}" />
<c:set var="isDeleted"   value="${not empty inquiry and (inquiry.status == 3 or inquiry.status eq '3')}" />
<c:set var="hasAnswer"   value="${not empty inquiry and not empty inquiry.answer}" />

<section class="aia-header">
  <div class="aia-header-left">
    <div class="pg-eyebrow">ADM · CS · INQUIRY ANSWER</div>
    <h1 class="pg-title">INQUIRY <span class="invert">ANSWER</span></h1>
    <p class="pg-desc">
      접수된 1:1 문의 내용을 확인하고 관리자 답변을 작성합니다.
      답변 완료 처리 후 작성자에게 안내될 수 있으니 내용을 정확히 검토하세요.
    </p>
  </div>

  <div class="aia-header-actions">
    <a class="aia-btn-ghost" href="${ctx}/admin/inquiryList.do">목록으로</a>
    <c:if test="${not empty inquiry}">
      <a class="aia-btn-ghost" href="${ctx}/admin/inquiryDetail.do?inquiry_num=${inquiry.inquiry_num}">상세보기</a>
    </c:if>
  </div>
</section>

<c:choose>
  <c:when test="${empty inquiry}">
    <section class="aia-empty-panel">
      <div class="aia-empty-icon">?</div>
      <div class="aia-empty-title">문의 정보를 찾을 수 없습니다.</div>
      <p class="aia-empty-desc">
        삭제되었거나 존재하지 않는 문의입니다. 문의 목록에서 다시 선택해주세요.
      </p>
      <a class="aia-empty-btn" href="${ctx}/admin/inquiryList.do">문의 목록으로 이동</a>
    </section>
  </c:when>

  <c:otherwise>
    <section class="aia-summary-grid" aria-label="답변 작성 요약">
      <div class="aia-summary-card ${isCompleted ? 'completed' : ''}">
        <div class="aia-summary-label">Status</div>
        <div class="aia-summary-value">
          <c:choose>
            <c:when test="${isDeleted}">삭제됨</c:when>
            <c:when test="${isCompleted}">답변완료</c:when>
            <c:otherwise>답변대기</c:otherwise>
          </c:choose>
        </div>
        <div class="aia-summary-sub">문의 처리 상태</div>
      </div>

      <div class="aia-summary-card">
        <div class="aia-summary-label">Inquiry No.</div>
        <div class="aia-summary-value">#<c:out value="${inquiry.inquiry_num}" /></div>
        <div class="aia-summary-sub">문의 고유 번호</div>
      </div>

      <div class="aia-summary-card">
        <div class="aia-summary-label">Writer</div>
        <div class="aia-summary-value">#<c:out value="${inquiry.user_num}" /></div>
        <div class="aia-summary-sub">작성자 회원 번호</div>
      </div>

      <div class="aia-summary-card ${hasAnswer ? 'completed' : 'danger'}">
        <div class="aia-summary-label">Answer</div>
        <div class="aia-summary-value">
          <c:choose>
            <c:when test="${hasAnswer}">수정모드</c:when>
            <c:otherwise>작성모드</c:otherwise>
          </c:choose>
        </div>
        <div class="aia-summary-sub">답변 입력 상태</div>
      </div>
    </section>

    <section class="aia-layout">
      <div class="aia-main-col">
        <article class="aia-panel aia-question-panel">
          <div class="aia-panel-head">
            <div>
              <div class="aia-panel-title">Inquiry Content</div>
              <div class="aia-panel-desc">사용자가 접수한 문의 원문입니다.</div>
            </div>
            <span class="aia-status ${isCompleted ? 'completed' : isDeleted ? 'deleted' : 'pending'}">
              <c:choose>
                <c:when test="${isDeleted}">DELETED</c:when>
                <c:when test="${isCompleted}">COMPLETED</c:when>
                <c:otherwise>PENDING</c:otherwise>
              </c:choose>
            </span>
          </div>

          <div class="aia-meta-grid">
            <div class="aia-meta-item">
              <span class="aia-meta-label">문의 번호</span>
              <span class="aia-meta-value">#<c:out value="${inquiry.inquiry_num}" /></span>
            </div>
            <div class="aia-meta-item">
              <span class="aia-meta-label">작성자</span>
              <span class="aia-meta-value">USER #<c:out value="${inquiry.user_num}" /></span>
            </div>
            <div class="aia-meta-item">
              <span class="aia-meta-label">접수일</span>
              <span class="aia-meta-value">
                <fmt:formatDate value="${inquiry.created_at}" pattern="yyyy.MM.dd" />
              </span>
            </div>
            <div class="aia-meta-item">
              <span class="aia-meta-label">답변일</span>
              <span class="aia-meta-value">
                <c:choose>
                  <c:when test="${not empty inquiry.answered_at}">
                    <fmt:formatDate value="${inquiry.answered_at}" pattern="yyyy.MM.dd" />
                  </c:when>
                  <c:otherwise>-</c:otherwise>
                </c:choose>
              </span>
            </div>
          </div>

          <div class="aia-question-title-wrap">
            <div class="aia-label">문의 제목</div>
            <h2 class="aia-question-title"><c:out value="${inquiry.title}" /></h2>
          </div>

          <div class="aia-question-content-wrap">
            <div class="aia-label">문의 내용</div>
            <div class="aia-question-content"><c:out value="${inquiry.content}" /></div>
          </div>
        </article>

        <article class="aia-panel aia-answer-panel">
          <div class="aia-panel-head">
            <div>
              <div class="aia-panel-title">Admin Answer</div>
              <div class="aia-panel-desc">
                답변은 최대 3,000자까지 입력할 수 있습니다. 저장 시 문의 상태가 답변완료로 변경됩니다.
              </div>
            </div>
            <span class="aia-answer-mode">
              <c:choose>
                <c:when test="${hasAnswer}">EDIT</c:when>
                <c:otherwise>WRITE</c:otherwise>
              </c:choose>
            </span>
          </div>

          <c:if test="${not empty errorMsg}">
            <div class="aia-alert danger">
              <span class="aia-alert-icon">!</span>
              <div>
                <div class="aia-alert-title">답변 저장 실패</div>
                <c:out value="${errorMsg}" />
              </div>
            </div>
          </c:if>

          <form class="aia-form" id="inquiryAnswerForm" method="post" action="${ctx}/admin/inquiryAnswer.do">
            <input type="hidden" name="inquiry_num" value="${inquiry.inquiry_num}" />

            <div class="aia-form-field">
              <label class="aia-form-label" for="answer">답변 내용 <span>*</span></label>
              <textarea class="aia-textarea"
                        id="answer"
                        name="answer"
                        maxlength="3000"
                        required
                        placeholder="문의에 대한 답변을 입력하세요."><c:out value="${inquiry.answer}" /></textarea>
              <div class="aia-field-bottom">
                <div class="aia-hint">기술 용어보다 사용자가 이해하기 쉬운 표현으로 작성하세요.</div>
                <div class="aia-count"><span id="answerCount">0</span> / 3000</div>
              </div>
            </div>

            <div class="aia-preview-box">
              <div class="aia-preview-head">
                <span>Preview</span>
                <button type="button" class="aia-mini-btn" id="togglePreviewBtn">미리보기 갱신</button>
              </div>
              <div class="aia-preview-content" id="answerPreview">
                답변 내용을 입력하면 이곳에 미리보기로 표시됩니다.
              </div>
            </div>

            <div class="aia-form-actions">
              <a class="aia-btn-ghost" href="${ctx}/admin/inquiryDetail.do?inquiry_num=${inquiry.inquiry_num}">취소</a>
              <button type="button" class="aia-btn-subtle" id="resetAnswerBtn">초기화</button>
              <button type="submit" class="aia-btn-primary">
                <c:choose>
                  <c:when test="${hasAnswer}">답변 수정 완료</c:when>
                  <c:otherwise>답변 등록</c:otherwise>
                </c:choose>
              </button>
            </div>
          </form>
        </article>
      </div>

      <aside class="aia-side-col">
        <section class="aia-side-card accent">
          <div class="aia-side-kicker">Processing Guide</div>
          <div class="aia-side-title">답변 처리 기준</div>
          <p class="aia-side-desc">
            사용자의 문의 내용을 먼저 확인한 뒤, 해결 방법과 후속 조치를 명확히 안내하세요.
            답변 저장 시 문의 상태가 답변완료로 변경됩니다.
          </p>
        </section>

        <section class="aia-side-card">
          <div class="aia-side-title small">문의 상태</div>
          <div class="aia-status-list">
            <div class="aia-status-row">
              <span class="dot pending"></span>
              <span>답변대기</span>
              <strong>답변 작성 필요</strong>
            </div>
            <div class="aia-status-row">
              <span class="dot completed"></span>
              <span>답변완료</span>
              <strong>수정 가능</strong>
            </div>
            <div class="aia-status-row">
              <span class="dot deleted"></span>
              <span>삭제됨</span>
              <strong>관리 주의</strong>
            </div>
          </div>
        </section>

        <section class="aia-side-card">
          <div class="aia-side-title small">빠른 이동</div>
          <div class="aia-quick-list">
            <a href="${ctx}/admin/inquiryList.do">문의 목록으로</a>
            <a href="${ctx}/admin/inquiryDetail.do?inquiry_num=${inquiry.inquiry_num}">문의 상세보기</a>
            <a href="${ctx}/admin/noticeWriteForm.do">공지사항 작성</a>
          </div>
        </section>

        <section class="aia-side-card">
          <div class="aia-side-title small">답변 작성 팁</div>
          <ul class="aia-guide-list">
            <li>문의 원인을 먼저 요약합니다.</li>
            <li>사용자가 바로 실행할 수 있는 해결 순서를 적습니다.</li>
            <li>처리가 필요한 경우 예상 처리 기준을 안내합니다.</li>
            <li>개인정보나 내부 DB 오류 메시지는 노출하지 않습니다.</li>
          </ul>
        </section>
      </aside>
    </section>
  </c:otherwise>
</c:choose>

<script>
(function() {
  document.addEventListener('DOMContentLoaded', function() {
    const form = document.getElementById('inquiryAnswerForm');
    const textarea = document.getElementById('answer');
    const count = document.getElementById('answerCount');
    const preview = document.getElementById('answerPreview');
    const resetBtn = document.getElementById('resetAnswerBtn');
    const previewBtn = document.getElementById('togglePreviewBtn');

    if (!form || !textarea) {
      return;
    }

    const originalValue = textarea.value;

    function updatePreview() {
      const value = textarea.value.trim();
      count.textContent = textarea.value.length;

      if (value.length === 0) {
        preview.textContent = '답변 내용을 입력하면 이곳에 미리보기로 표시됩니다.';
        preview.classList.add('empty');
      } else {
        preview.textContent = value;
        preview.classList.remove('empty');
      }
    }

    textarea.addEventListener('input', updatePreview);

    if (previewBtn) {
      previewBtn.addEventListener('click', updatePreview);
    }

    if (resetBtn) {
      resetBtn.addEventListener('click', function() {
        if (confirm('입력 중인 답변을 처음 상태로 되돌리겠습니까?')) {
          textarea.value = originalValue;
          textarea.focus();
          updatePreview();
        }
      });
    }

    form.addEventListener('submit', function(event) {
      const value = textarea.value.trim();

      if (value.length === 0) {
        event.preventDefault();
        alert('답변 내용을 입력하세요.');
        textarea.focus();
        return;
      }

      if (value.length > 3000) {
        event.preventDefault();
        alert('답변 내용은 최대 3000자까지 입력할 수 있습니다.');
        textarea.focus();
        return;
      }

      if (!confirm('문의 답변을 저장하시겠습니까?')) {
        event.preventDefault();
      }
    });

    updatePreview();
  });
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
