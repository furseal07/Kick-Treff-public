<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--    
  ════════════════════════════════════════════════════════════════
   COM-COMMUNITY-WRITE · community/writeForm.jsp
   자유게시판 글쓰기 화면

   URL 예시:
     GET  /com/community/writeForm.do
     POST /com/community/write.do

   Action에서 선택적으로 넘길 값:
     - post     : 작성 실패 시 재표시용 VO 또는 Map
     - errorMsg : 서버 검증 실패 메시지

   form parameter:
     - category : 1=자유게시판, 2=정보, 3=경기 후기, 4=팀원 모집
     - title
     - content
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="자유게시판 글쓰기" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss" value="community-write.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="cw-page">

  <%-- LEFT: community navigation --%>
  <aside class="cw-left">
    <div class="cw-left-section">
      <div class="cw-left-label">BOARD</div>
      <a class="cw-left-item on" href="${ctx}/com/community/list.do">
        <span class="cw-left-icon">📝</span>
        <span class="cw-left-text">자유게시판</span>
      </a>
      <a class="cw-left-item" href="${ctx}/com/community/list.do?category=4">
        <span class="cw-left-icon">🤝</span>
        <span class="cw-left-text">팀원 모집</span>
      </a>
      <a class="cw-left-item" href="${ctx}/com/community/list.do?category=2">
        <span class="cw-left-icon">💡</span>
        <span class="cw-left-text">정보 공유</span>
      </a>
      <a class="cw-left-item" href="${ctx}/com/community/list.do?category=3">
        <span class="cw-left-icon">🏆</span>
        <span class="cw-left-text">경기 후기</span>
      </a>
    </div>

    <div class="cw-left-divider"></div>

    <div class="cw-left-section">
      <div class="cw-left-label">SUPPORT</div>
      <a class="cw-left-item" href="${ctx}/com/notice/list.do">
        <span class="cw-left-icon">📢</span>
        <span class="cw-left-text">공지사항</span>
      </a>
      <a class="cw-left-item" href="${ctx}/cs/faq.do">
        <span class="cw-left-icon">?</span>
        <span class="cw-left-text">FAQ</span>
      </a>
      <a class="cw-left-item" href="${ctx}/cs/inquiryWriteForm.do">
        <span class="cw-left-icon">💬</span>
        <span class="cw-left-text">1:1 문의</span>
      </a>
    </div>

    <div class="cw-left-card">
      <div class="cw-left-card-title">WRITE GUIDE</div>
      <p>매치 모집, 팀 홍보, 경기 후기, 팁 공유는 자유롭게 작성할 수 있습니다.</p>
    </div>
  </aside>

  <%-- MAIN --%>
  <main class="cw-main">

    <div class="cw-topbar">
      <div>
        <div class="cw-kicker">COM · COMMUNITY · WRITE</div>
        <h1 class="cw-title">FREE BOARD <span>WRITE</span></h1>
        <p class="cw-desc">아마추어 축구와 풋살 커뮤니티에 공유할 이야기를 작성하세요.</p>
      </div>
      <a class="cw-list-btn" href="${ctx}/com/community/list.do">목록으로</a>
    </div>

    <c:if test="${not empty errorMsg}">
      <div class="cw-alert danger">
        <span class="cw-alert-icon">!</span>
        <div>
          <div class="cw-alert-title">작성 실패</div>
          <div class="cw-alert-msg"><c:out value="${errorMsg}" /></div>
        </div>
      </div>
    </c:if>

    <section class="cw-form-card">
      <form class="cw-form" id="communityWriteForm" method="post" action="${ctx}/com/community/write.do">

        <div class="cw-form-head">
          <div>
            <div class="cw-form-title">게시글 작성</div>
            <div class="cw-form-sub">제목과 본문은 필수 입력 항목입니다.</div>
          </div>
          <div class="cw-form-badge">PUBLIC</div>
        </div>

        <div class="cw-field-grid">
          <div class="cw-field category">
            <label class="cw-label" for="category">카테고리 <span>*</span></label>
            <select class="cw-select" id="category" name="category" required>
              <option value="0" <c:if test="${post.category eq 0 or param.category eq '0'}">selected</c:if>>자유</option>
              <option value="1" <c:if test="${post.category eq 4 or param.category eq '1'}">selected</c:if>>팀원 모집</option>
              <option value="2" <c:if test="${post.category eq 2 or param.category eq '2'}">selected</c:if>>정보</option>
              <option value="3" <c:if test="${post.category eq 3 or param.category eq '3'}">selected</c:if>>경기 후기</option>
            </select>
            <div class="cw-help">작성 주제에 맞는 카테고리를 선택하세요.</div>
          </div>

          <div class="cw-field title">
            <div class="cw-label-row">
              <label class="cw-label" for="title">제목 <span>*</span></label>
              <span class="cw-count"><em id="titleCount">0</em>/100</span>
            </div>
            <input class="cw-input"
                   id="title"
                   name="title"
                   type="text"
                   maxlength="100"
                   placeholder="제목을 입력하세요"
                   value="${fn:escapeXml(post.title)}"
                   required>
            <div class="cw-help">검색 결과와 목록에 표시됩니다. 핵심 내용을 짧게 적어주세요.</div>
          </div>
        </div>

        <div class="cw-field">
          <div class="cw-label-row">
            <label class="cw-label" for="content">본문 <span>*</span></label>
            <span class="cw-count"><em id="contentCount">0</em>/4000</span>
          </div>
          <textarea class="cw-textarea"
                    id="content"
                    name="content"
                    maxlength="4000"
                    placeholder="내용을 입력하세요. 과도한 비방, 욕설, 개인정보 노출은 제한될 수 있습니다."
                    required><c:out value="${post.content}" /></textarea>
          <div class="cw-help">줄바꿈은 그대로 유지됩니다. HTML 태그는 화면에서 문자로 처리하는 것을 권장합니다.</div>
        </div>

        <div class="cw-preview" id="previewBox">
          <div class="cw-preview-head">
            <span>PREVIEW</span>
            <button type="button" id="previewToggle" class="cw-preview-toggle">미리보기 새로고침</button>
          </div>
          <div class="cw-preview-title" id="previewTitle">제목 미리보기</div>
          <div class="cw-preview-content" id="previewContent">본문 미리보기가 여기에 표시됩니다.</div>
        </div>

        <div class="cw-actions">
          <a class="cw-btn ghost" href="${ctx}/com/community/list.do">취소</a>
          <button type="button" class="cw-btn outline" id="draftBtn">초기화</button>
          <button type="submit" class="cw-btn primary">등록하기 →</button>
        </div>

      </form>
    </section>
  </main>

  <%-- RIGHT GUIDE --%>
  <aside class="cw-right">
    <section class="cw-side-block">
      <h2 class="cw-side-title">POSTING RULES</h2>
      <div class="cw-rule-list">
        <div class="cw-rule-item">
          <span class="n">01</span>
          <div>
            <strong>개인정보 보호</strong>
            <p>전화번호, 계좌번호 등 민감한 정보는 공개 게시글에 남기지 마세요.</p>
          </div>
        </div>
        <div class="cw-rule-item">
          <span class="n">02</span>
          <div>
            <strong>비방 금지</strong>
            <p>특정 팀 또는 개인에 대한 비방, 욕설, 혐오 표현은 삭제될 수 있습니다.</p>
          </div>
        </div>
        <div class="cw-rule-item">
          <span class="n">03</span>
          <div>
            <strong>카테고리 준수</strong>
            <p>팀원 모집, 정보, 경기 후기는 알맞은 카테고리로 작성해주세요.</p>
          </div>
        </div>
      </div>
    </section>

    <section class="cw-side-block">
      <h2 class="cw-side-title">QUICK LINKS</h2>
      <div class="cw-quick-list">
        <a href="${ctx}/com/community/list.do">자유게시판 목록 <span>→</span></a>
        <a href="${ctx}/com/team/list.do">클럽 찾기 <span>→</span></a>
        <a href="${ctx}/com/match/list.do">매치 찾기 <span>→</span></a>
        <a href="${ctx}/com/notice/list.do">공지사항 <span>→</span></a>
      </div>
    </section>

    <section class="cw-side-block accent">
      <div class="cw-accent-label">KICK-TREFF</div>
      <p>좋은 글은 팀과 매치를 연결합니다. 함께 뛸 사람을 찾고, 경기 경험을 나누세요.</p>
    </section>
  </aside>

</div>

<script>
(function() {
  document.addEventListener('DOMContentLoaded', function() {
    const form = document.getElementById('communityWriteForm');
    const title = document.getElementById('title');
    const content = document.getElementById('content');
    const titleCount = document.getElementById('titleCount');
    const contentCount = document.getElementById('contentCount');
    const previewTitle = document.getElementById('previewTitle');
    const previewContent = document.getElementById('previewContent');
    const previewToggle = document.getElementById('previewToggle');
    const draftBtn = document.getElementById('draftBtn');

    function escapeHtml(str) {
      return str
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#039;');
    }

    function updateCount() {
      titleCount.textContent = title.value.length;
      contentCount.textContent = content.value.length;
    }

    function updatePreview() {
      const titleText = title.value.trim();
      const contentText = content.value.trim();

      previewTitle.textContent = titleText.length > 0 ? titleText : '제목 미리보기';
      previewContent.innerHTML = contentText.length > 0
        ? escapeHtml(contentText).replace(/\n/g, '<br>')
        : '본문 미리보기가 여기에 표시됩니다.';
    }

    title.addEventListener('input', function() {
      updateCount();
      updatePreview();
    });

    content.addEventListener('input', function() {
      updateCount();
      updatePreview();
    });

    previewToggle.addEventListener('click', updatePreview);

    draftBtn.addEventListener('click', function() {
      if (confirm('입력한 내용을 초기화하시겠습니까?')) {
        title.value = '';
        content.value = '';
        updateCount();
        updatePreview();
        title.focus();
      }
    });

    form.addEventListener('submit', function(e) {
      if (title.value.trim().length < 2) {
        e.preventDefault();
        alert('제목은 2자 이상 입력하세요.');
        title.focus();
        return;
      }

      if (content.value.trim().length < 10) {
        e.preventDefault();
        alert('본문은 10자 이상 입력하세요.');
        content.focus();
        return;
      }
    });

    updateCount();
    updatePreview();
  });
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
