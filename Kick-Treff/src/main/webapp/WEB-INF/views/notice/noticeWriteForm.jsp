<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  ════════════════════════════════════════════════════════════════
   ADM-CS-NOTICE-WRITE · cs/noticeWriteForm.jsp
   공지사항 작성 화면 (관리자용)

   권장 URL:
     - 화면 진입 : /admin/noticeWriteForm.do 또는 /adm/notice/writeForm.do
     - 등록 처리 : /admin/noticeWrite.do

   현재 DB notice 테이블 기준:
     - notice_num, title, content, created_at, updated_at
     - pinned, status, view_count, image 컬럼은 아직 없음

   Controller/Action 처리 권장:
     - 관리자 권한 체크
     - title/content null 또는 blank 검증
     - title 최대 50자, content 최대 4000자
     - 등록 완료 후 관리자 공지 목록 또는 일반 공지 목록으로 redirect
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="공지사항 작성" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="adm-notice" />
<c:set var="pageCss"    value="notice-write.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="nw-wrap">

  <div class="nw-breadcrumb">
    <a href="${ctx}/adm/dashboard.do">ADMIN</a>
    <span>›</span>
    <a href="${ctx}/adm/notice/list.do">NOTICE</a>
    <span>›</span>
    <strong>WRITE</strong>
  </div>

  <section class="nw-hero">
    <div class="nw-hero-left">
      <div class="nw-kicker">ADM · CS · NOTICE</div>
      <h1 class="nw-title">WRITE <span>NOTICE</span></h1>
      <p class="nw-desc">
        사용자에게 노출되는 공식 공지사항을 작성합니다. 시스템 점검, 정책 변경, 이벤트 안내처럼
        서비스 이용에 필요한 주요 내용을 간결하고 명확하게 등록하세요.
      </p>
    </div>

    <div class="nw-hero-right">
      <div class="nw-status-card">
        <div class="nw-status-icon">📢</div>
        <div>
          <div class="nw-status-label">PUBLISH MODE</div>
          <div class="nw-status-value">즉시 게시</div>
        </div>
      </div>
    </div>
  </section>

  <c:if test="${not empty errorMsg}">
    <div class="nw-alert danger">
      <div class="nw-alert-icon">✕</div>
      <div>
        <div class="nw-alert-title">공지사항 등록 실패</div>
        <div class="nw-alert-text"><c:out value="${errorMsg}" /></div>
      </div>
    </div>
  </c:if>

  <c:if test="${param.created eq '1'}">
    <div class="nw-alert success">
      <div class="nw-alert-icon">✓</div>
      <div>
        <div class="nw-alert-title">공지사항 등록 완료</div>
        <div class="nw-alert-text">공지사항이 정상적으로 등록되었습니다.</div>
      </div>
    </div>
  </c:if>

  <form class="nw-form" id="noticeWriteForm" method="post" action="${ctx}/admin/noticeWrite.do">

    <div class="nw-layout">

      <%-- MAIN FORM --%>
      <main class="nw-main">

        <section class="nw-panel">
          <div class="nw-panel-head">
            <div>
              <div class="nw-panel-kicker">01 · REQUIRED</div>
              <h2 class="nw-panel-title">기본 정보</h2>
            </div>
            <span class="nw-required-badge">필수 입력</span>
          </div>

          <div class="nw-panel-body">
            <div class="nw-field">
              <label class="nw-label" for="title">
                제목 <span class="nw-req">*</span>
              </label>
              <input class="nw-input"
                     type="text"
                     id="title"
                     name="title"
                     maxlength="50"
                     placeholder="공지사항 제목을 입력하세요"
                     value="${notice.title}"
                     autocomplete="off"
                     required>
              <div class="nw-field-bottom">
                <span class="nw-help">현재 DB 기준 제목은 최대 50자까지 저장됩니다.</span>
                <span class="nw-count"><span id="titleCount">0</span>/50</span>
              </div>
            </div>

            <div class="nw-field">
              <label class="nw-label" for="content">
                본문 <span class="nw-req">*</span>
              </label>
              <textarea class="nw-textarea"
                        id="content"
                        name="content"
                        maxlength="4000"
                        placeholder="공지 내용을 입력하세요. 줄바꿈은 상세 화면에서 그대로 표시됩니다."
                        required><c:out value="${notice.content}" /></textarea>
              <div class="nw-field-bottom">
                <span class="nw-help">시스템 점검 시간, 적용 일자, 사용자 행동 안내를 포함하면 좋아요.</span>
                <span class="nw-count"><span id="contentCount">0</span>/4000</span>
              </div>
            </div>
          </div>
        </section>

        <section class="nw-panel">
          <div class="nw-panel-head slim">
            <div>
              <div class="nw-panel-kicker">02 · OPTION</div>
              <h2 class="nw-panel-title">게시 옵션</h2>
            </div>
          </div>

          <div class="nw-panel-body compact">
            <div class="nw-option-grid">
              <label class="nw-check disabled">
                <input type="checkbox" name="pinned" value="1" disabled>
                <span class="nw-check-box"></span>
                <span class="nw-check-body">
                  <strong>중요 공지 상단 고정</strong>
                  <em>현재 notice 테이블에 pinned 컬럼이 없어 화면 표시용입니다.</em>
                </span>
              </label>

              <label class="nw-check checked">
                <input type="checkbox" name="publishNow" value="1" checked disabled>
                <span class="nw-check-box"></span>
                <span class="nw-check-body">
                  <strong>등록 즉시 게시</strong>
                  <em>예약 게시 기능 없이 등록 즉시 사용자 목록에 노출됩니다.</em>
                </span>
              </label>
            </div>

            <div class="nw-upload-disabled">
              <div class="nw-upload-icon">🖼</div>
              <div class="nw-upload-body">
                <div class="nw-upload-title">첨부 이미지</div>
                <div class="nw-upload-desc">
                  요구사항에는 첨부 이미지가 있으나 현재 notice 테이블에는 이미지 컬럼이 없습니다.
                  DB 컬럼 또는 별도 파일 테이블 추가 후 활성화하세요.
                </div>
              </div>
              <button type="button" class="nw-mini-btn" disabled>준비중</button>
            </div>
          </div>
        </section>

        <section class="nw-preview" id="noticePreview" hidden>
          <div class="nw-preview-head">
            <div class="nw-preview-kicker">LIVE PREVIEW</div>
            <button type="button" class="nw-preview-close" id="previewCloseBtn">닫기</button>
          </div>
          <div class="nw-preview-title" id="previewTitle">제목 미입력</div>
          <div class="nw-preview-meta">KICK-TREFF 운영팀 · <span>방금 전</span></div>
          <div class="nw-preview-content" id="previewContent">본문 미입력</div>
        </section>

        <div class="nw-actions">
          <a class="nw-btn ghost" href="${ctx}/adm/notice/list.do">목록</a>
          <button type="button" class="nw-btn outline" id="previewBtn">미리보기</button>
          <button type="reset" class="nw-btn muted">초기화</button>
          <button type="submit" class="nw-btn primary">공지 등록 <span>→</span></button>
        </div>

      </main>

      <%-- RIGHT GUIDE --%>
      <aside class="nw-side">
        <section class="nw-side-card writer">
          <div class="nw-side-title">작성 정보</div>
          <div class="nw-writer">
            <div class="nw-writer-avatar">A</div>
            <div>
              <div class="nw-writer-name">
                <c:choose>
                  <c:when test="${not empty sessionScope.loginUser.nickname}">
                    <c:out value="${sessionScope.loginUser.nickname}" />
                  </c:when>
                  <c:otherwise>관리자</c:otherwise>
                </c:choose>
              </div>
              <div class="nw-writer-role">KICK-TREFF ADMIN</div>
            </div>
          </div>
          <div class="nw-side-row">
            <span>상태</span>
            <strong>즉시 게시</strong>
          </div>
          <div class="nw-side-row">
            <span>댓글</span>
            <strong>미사용</strong>
          </div>
          <div class="nw-side-row">
            <span>작성일</span>
            <strong>자동 기록</strong>
          </div>
        </section>

        <section class="nw-side-card">
          <div class="nw-side-title">작성 가이드</div>
          <ul class="nw-guide-list">
            <li>제목은 사용자가 한눈에 이해할 수 있도록 작성하세요.</li>
            <li>점검 공지는 날짜, 시작 시간, 종료 시간을 반드시 포함하세요.</li>
            <li>정책 변경은 적용일과 변경 전후 내용을 함께 안내하세요.</li>
            <li>개인정보, 내부 계정, DB 오류 메시지는 공지에 노출하지 마세요.</li>
          </ul>
        </section>

        <section class="nw-side-card dark">
          <div class="nw-side-title">빠른 이동</div>
          <a class="nw-quick" href="${ctx}/adm/notice/list.do">
            <span>📋</span> 관리자 공지 목록 <em>→</em>
          </a>
          <a class="nw-quick" href="${ctx}/com/notice/list.do" target="_blank">
            <span>📢</span> 사용자 공지 목록 <em>→</em>
          </a>
          <a class="nw-quick" href="${ctx}/adm/dashboard.do">
            <span>⚙</span> 관리자 대시보드 <em>→</em>
          </a>
        </section>
      </aside>

    </div>
  </form>
</div>

<script>
(function() {
  const form = document.getElementById('noticeWriteForm');
  const title = document.getElementById('title');
  const content = document.getElementById('content');
  const titleCount = document.getElementById('titleCount');
  const contentCount = document.getElementById('contentCount');
  const preview = document.getElementById('noticePreview');
  const previewBtn = document.getElementById('previewBtn');
  const previewCloseBtn = document.getElementById('previewCloseBtn');
  const previewTitle = document.getElementById('previewTitle');
  const previewContent = document.getElementById('previewContent');

  function updateCount() {
    titleCount.textContent = title.value.length;
    contentCount.textContent = content.value.length;
  }

  function normalize(value) {
    return value.replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }

  title.addEventListener('input', updateCount);
  content.addEventListener('input', updateCount);
  form.addEventListener('reset', function() {
    setTimeout(updateCount, 0);
    preview.hidden = true;
  });

  previewBtn.addEventListener('click', function() {
    const t = title.value.trim();
    const c = content.value.trim();

    previewTitle.textContent = t.length > 0 ? t : '제목 미입력';
    previewContent.innerHTML = normalize(c.length > 0 ? c : '본문 미입력').replace(/\n/g, '<br>');
    preview.hidden = false;
    preview.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  });

  previewCloseBtn.addEventListener('click', function() {
    preview.hidden = true;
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
