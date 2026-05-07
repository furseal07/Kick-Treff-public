<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  ════════════════════════════════════════════════════════════════
   ADM-CS-NOTICE-UPDATE · cs/noticeUpdateForm.jsp
   공지사항 수정 화면 (관리자용)

   권장 URL:
     - 화면 진입 : /admin/noticeUpdateForm.do?notice_num=N
     - 수정 처리 : /admin/noticeUpdate.do

   현재 프로젝트 Action 기준:
     - AdminNoticeUpdateAction은 notice_num, title, content 파라미터를 받음
     - NoticeVO getter는 notice.notice_num / notice.title / notice.content 사용

   현재 DB notice 테이블 기준:
     - notice_num, title, content, created_at, updated_at
     - pinned, status, view_count, image 컬럼은 아직 없음
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="ctx"        value="${pageContext.request.contextPath}" />
<c:set var="pageTitle"  value="공지사항 수정" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="adm-notice" />
<c:set var="pageCss"    value="notice-update.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="noticeId" value="${notice.notice_num}" />
<c:if test="${empty noticeId}">
  <c:set var="noticeId" value="${param.notice_num}" />
</c:if>
<c:if test="${empty noticeId}">
  <c:set var="noticeId" value="${param.noticeNum}" />
</c:if>

<div class="nu-wrap">

  <div class="nu-breadcrumb">
    <a href="${ctx}/adm/dashboard.do">ADMIN</a>
    <span>›</span>
    <a href="${ctx}/adm/notice/list.do">NOTICE</a>
    <span>›</span>
    <strong>UPDATE</strong>
  </div>

  <section class="nu-hero">
    <div class="nu-hero-left">
      <div class="nu-kicker">ADM · CS · NOTICE</div>
      <h1 class="nu-title">UPDATE <span>NOTICE</span></h1>
      <p class="nu-desc">
        등록된 공식 공지사항의 제목과 본문을 수정합니다. 수정 완료 시 최종 수정일이 자동으로 기록되며,
        사용자 공지 상세 화면에는 “수정됨” 상태로 노출할 수 있습니다.
      </p>
    </div>

    <div class="nu-hero-right">
      <div class="nu-status-card">
        <div class="nu-status-icon">✎</div>
        <div>
          <div class="nu-status-label">EDIT MODE</div>
          <div class="nu-status-value">수정 중</div>
        </div>
      </div>
    </div>
  </section>

  <c:if test="${empty notice and empty noticeId}">
    <div class="nu-alert danger">
      <div class="nu-alert-icon">✕</div>
      <div>
        <div class="nu-alert-title">공지사항 정보 없음</div>
        <div class="nu-alert-text">수정할 공지사항 번호가 전달되지 않았습니다. 공지사항 목록에서 다시 진입하세요.</div>
      </div>
    </div>
  </c:if>

  <c:if test="${not empty errorMsg}">
    <div class="nu-alert danger">
      <div class="nu-alert-icon">✕</div>
      <div>
        <div class="nu-alert-title">공지사항 수정 실패</div>
        <div class="nu-alert-text"><c:out value="${errorMsg}" /></div>
      </div>
    </div>
  </c:if>

  <c:if test="${param.updated eq '1'}">
    <div class="nu-alert success">
      <div class="nu-alert-icon">✓</div>
      <div>
        <div class="nu-alert-title">공지사항 수정 완료</div>
        <div class="nu-alert-text">공지사항 내용이 정상적으로 저장되었습니다.</div>
      </div>
    </div>
  </c:if>

  <form class="nu-form" id="noticeUpdateForm" method="post" action="${ctx}/admin/noticeUpdate.do">
    <input type="hidden" name="notice_num" value="${noticeId}">

    <div class="nu-layout">

      <%-- MAIN FORM --%>
      <main class="nu-main">

        <section class="nu-panel">
          <div class="nu-panel-head">
            <div>
              <div class="nu-panel-kicker">01 · REQUIRED</div>
              <h2 class="nu-panel-title">공지 내용 수정</h2>
            </div>
            <span class="nu-required-badge">필수 입력</span>
          </div>

          <div class="nu-panel-body">
            <div class="nu-field">
              <label class="nu-label" for="title">
                제목 <span class="nu-req">*</span>
              </label>
              <input class="nu-input"
                     type="text"
                     id="title"
                     name="title"
                     maxlength="50"
                     placeholder="공지사항 제목을 입력하세요"
                     value="${notice.title}"
                     autocomplete="off"
                     required>
              <div class="nu-field-bottom">
                <span class="nu-help">현재 DB 기준 제목은 최대 50자까지 저장됩니다.</span>
                <span class="nu-count"><span id="titleCount">0</span>/50</span>
              </div>
            </div>

            <div class="nu-field">
              <label class="nu-label" for="content">
                본문 <span class="nu-req">*</span>
              </label>
              <textarea class="nu-textarea"
                        id="content"
                        name="content"
                        maxlength="4000"
                        placeholder="수정할 공지 내용을 입력하세요. 줄바꿈은 상세 화면에서 그대로 표시됩니다."
                        required><c:out value="${notice.content}" /></textarea>
              <div class="nu-field-bottom">
                <span class="nu-help">정책 변경, 점검 시간, 적용 일자 등 핵심 정보를 누락하지 않았는지 확인하세요.</span>
                <span class="nu-count"><span id="contentCount">0</span>/4000</span>
              </div>
            </div>
          </div>
        </section>

        <section class="nu-panel">
          <div class="nu-panel-head slim">
            <div>
              <div class="nu-panel-kicker">02 · CURRENT DB LIMIT</div>
              <h2 class="nu-panel-title">게시 옵션</h2>
            </div>
          </div>

          <div class="nu-panel-body compact">
            <div class="nu-option-grid">
              <label class="nu-check disabled">
                <input type="checkbox" name="pinned" value="1" disabled>
                <span class="nu-check-box"></span>
                <span class="nu-check-body">
                  <strong>중요 공지 상단 고정</strong>
                  <em>현재 notice 테이블에 pinned 컬럼이 없어 수정 저장 대상이 아닙니다.</em>
                </span>
              </label>

              <label class="nu-check checked">
                <input type="checkbox" name="publishNow" value="1" checked disabled>
                <span class="nu-check-box"></span>
                <span class="nu-check-body">
                  <strong>게시 상태 유지</strong>
                  <em>현재 notice 테이블에는 status 컬럼이 없으므로 저장된 공지는 즉시 조회 대상으로 유지됩니다.</em>
                </span>
              </label>
            </div>

            <div class="nu-upload-disabled">
              <div class="nu-upload-icon">🖼</div>
              <div class="nu-upload-body">
                <div class="nu-upload-title">첨부 이미지 수정</div>
                <div class="nu-upload-desc">
                  요구사항에는 첨부 이미지 수정이 포함되지만 현재 notice 테이블에는 이미지 컬럼이 없습니다.
                  DB 컬럼 또는 별도 파일 테이블 추가 후 활성화하세요.
                </div>
              </div>
              <button type="button" class="nu-mini-btn" disabled>준비중</button>
            </div>
          </div>
        </section>

        <section class="nu-preview" id="noticePreview" hidden>
          <div class="nu-preview-head">
            <div class="nu-preview-kicker">UPDATE PREVIEW</div>
            <button type="button" class="nu-preview-close" id="previewCloseBtn">닫기</button>
          </div>
          <div class="nu-preview-title" id="previewTitle">제목 미입력</div>
          <div class="nu-preview-meta">KICK-TREFF 운영팀 · <span>수정 미리보기</span></div>
          <div class="nu-preview-content" id="previewContent">본문 미입력</div>
        </section>

        <div class="nu-actions">
          <a class="nu-btn ghost" href="${ctx}/adm/notice/list.do">목록</a>
          <a class="nu-btn ghost" id="cancelBtn" href="${ctx}/cs/noticeDetail.do?notice_num=${noticeId}">취소</a>
          <button type="button" class="nu-btn outline" id="previewBtn">미리보기</button>
          <button type="reset" class="nu-btn muted">원본 복구</button>
          <button type="submit" class="nu-btn primary">수정 저장 <span>→</span></button>
        </div>

      </main>

      <%-- RIGHT GUIDE --%>
      <aside class="nu-side">
        <section class="nu-side-card writer">
          <div class="nu-side-title">공지 정보</div>
          <div class="nu-notice-id-card">
            <div class="nu-notice-id-label">NOTICE NO.</div>
            <div class="nu-notice-id-value">
              <c:choose>
                <c:when test="${not empty noticeId}">#<c:out value="${noticeId}" /></c:when>
                <c:otherwise>-</c:otherwise>
              </c:choose>
            </div>
          </div>

          <div class="nu-side-row">
            <span>작성일</span>
            <strong>
              <c:choose>
                <c:when test="${not empty notice.create_at}">
                  <fmt:formatDate value="${notice.create_at}" pattern="yyyy.MM.dd" />
                </c:when>
                <c:otherwise>기록 없음</c:otherwise>
              </c:choose>
            </strong>
          </div>
          <div class="nu-side-row">
            <span>최종 수정일</span>
            <strong>
              <c:choose>
                <c:when test="${not empty notice.updated_at}">
                  <fmt:formatDate value="${notice.updated_at}" pattern="yyyy.MM.dd" />
                </c:when>
                <c:otherwise>수정 전</c:otherwise>
              </c:choose>
            </strong>
          </div>
          <div class="nu-side-row">
            <span>수정 후</span>
            <strong>updated_at 자동 기록</strong>
          </div>
        </section>

        <section class="nu-side-card">
          <div class="nu-side-title">수정 체크리스트</div>
          <ul class="nu-guide-list">
            <li>정책이나 일정이 바뀐 경우 적용 일자를 반드시 명시하세요.</li>
            <li>점검 공지는 시작 시간과 종료 시간을 함께 작성하세요.</li>
            <li>기존 공지의 의미가 바뀌는 수정은 본문 하단에 수정 사유를 남기는 것을 권장합니다.</li>
            <li>개인정보, 내부 계정, DB 오류 메시지는 사용자 공지에 노출하지 마세요.</li>
          </ul>
        </section>

        <section class="nu-side-card dark">
          <div class="nu-side-title">빠른 이동</div>
          <a class="nu-quick" href="${ctx}/adm/notice/list.do">
            <span>📋</span> 관리자 공지 목록 <em>→</em>
          </a>
          <a class="nu-quick" href="${ctx}/cs/noticeDetail.do?notice_num=${noticeId}" target="_blank">
            <span>📢</span> 사용자 상세 보기 <em>→</em>
          </a>
          <a class="nu-quick" href="${ctx}/com/notice/list.do" target="_blank">
            <span>🌐</span> 사용자 공지 목록 <em>→</em>
          </a>
        </section>
      </aside>

    </div>
  </form>
</div>

<script>
(function() {
  const form = document.getElementById('noticeUpdateForm');
  const title = document.getElementById('title');
  const content = document.getElementById('content');
  const titleCount = document.getElementById('titleCount');
  const contentCount = document.getElementById('contentCount');
  const preview = document.getElementById('noticePreview');
  const previewBtn = document.getElementById('previewBtn');
  const previewCloseBtn = document.getElementById('previewCloseBtn');
  const previewTitle = document.getElementById('previewTitle');
  const previewContent = document.getElementById('previewContent');
  const cancelBtn = document.getElementById('cancelBtn');

  const initialTitle = title.value;
  const initialContent = content.value;

  function updateCount() {
    titleCount.textContent = title.value.length;
    contentCount.textContent = content.value.length;
  }

  function hasChanged() {
    return title.value !== initialTitle || content.value !== initialContent;
  }

  function escapeHtml(value) {
    return value
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#039;');
  }

  title.addEventListener('input', updateCount);
  content.addEventListener('input', updateCount);

  form.addEventListener('reset', function() {
    setTimeout(function() {
      updateCount();
      preview.hidden = true;
    }, 0);
  });

  previewBtn.addEventListener('click', function() {
    const t = title.value.trim();
    const c = content.value.trim();

    previewTitle.textContent = t.length > 0 ? t : '제목 미입력';
    previewContent.innerHTML = escapeHtml(c.length > 0 ? c : '본문 미입력').replace(/\n/g, '<br>');
    preview.hidden = false;
    preview.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  });

  previewCloseBtn.addEventListener('click', function() {
    preview.hidden = true;
  });

  cancelBtn.addEventListener('click', function(event) {
    if (hasChanged() && !confirm('수정 중인 내용이 저장되지 않았습니다. 정말 나가시겠습니까?')) {
      event.preventDefault();
    }
  });

  form.addEventListener('submit', function(event) {
    if (title.value.trim().length === 0) {
      event.preventDefault();
      alert('공지 제목을 입력하세요.');
      title.focus();
      return;
    }

    if (content.value.trim().length === 0) {
      event.preventDefault();
      alert('공지 내용을 입력하세요.');
      content.focus();
    }
  });

  updateCount();
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
