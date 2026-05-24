<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  ════════════════════════════════════════════════════════════════
   COM-NOTICE-DETAIL · common/notice/detail.jsp
   공지사항 상세 (일반 사용자용)
   URL: /com/notice/detail.do?noticeNum=N

   특징:
     - 비로그인 접근 가능
     - 좌측 커뮤니티/고객센터 사이드바
     - 공지 제목/본문/작성일/수정일/조회수 표시
     - 이전/다음 공지 이동
     - 댓글 기능 없음

   Controller에서 권장 request attribute:
     - notice          : NoticeVO
     - noticeViewCount : int (DB 컬럼 없으면 0 또는 별도 집계값)
     - prevNotice      : NoticeVO 또는 null
     - nextNotice      : NoticeVO 또는 null
     - recentNotices   : List<NoticeVO>
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="공지사항 상세" />
<c:set var="activeNav" value="cs" />
<c:set var="pageCss"   value="notice-detail.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="nd-page">

  <%-- LEFT SIDEBAR --%>
	<c:set var="commSideClass" value="nd-left" />
	<c:set var="commSidePrefix" value="nd-left" />
	<c:set var="commActive" value="notice" />
	<%@ include file="/WEB-INF/views/common/sidebar_community.jsp" %>

  <%-- MAIN CONTENT --%>
  <main class="nd-main">

    <div class="nd-breadcrumb">
      <a href="${ctx}/com/community/list.do">COMMUNITY</a>
      <span>›</span>
      <a href="${ctx}/com/notice/list.do">NOTICE</a>
      <span>›</span>
      <strong>DETAIL</strong>
    </div>

    <section class="nd-hero">
      <div>
        <div class="nd-kicker">COM · CS · NOTICE</div>
        <h1 class="nd-title">NOTICE <span>Board</span></h1>
        <p class="nd-desc">
          KICK-TREFF의 정책 변경, 시스템 점검, 이벤트 안내 등 중요한 공지 내용을 확인하세요.
        </p>
      </div>
      <div class="nd-hero-mark">📢</div>
    </section>

    <article class="nd-article">
      <div class="nd-article-head">
        <div class="nd-badge-row">
          <span class="nd-badge nd-badge-lime">OFFICIAL</span>
          <span class="nd-badge">공지사항</span>
          <c:if test="${not empty notice.updatedAt}">
            <span class="nd-badge nd-badge-muted">수정됨</span>
          </c:if>
        </div>

        <h2 class="nd-notice-title">
          <c:choose>
            <c:when test="${not empty notice.title}">
              <c:out value="${notice.title}" />
            </c:when>
            <c:otherwise>
              KICK-TREFF 서비스 이용 안내 및 공지사항 상세 예시
            </c:otherwise>
          </c:choose>
        </h2>

        <div class="nd-meta-grid">
          <div class="nd-meta-item">
            <span class="nd-meta-label">NOTICE NO.</span>
            <span class="nd-meta-value">
              <c:choose>
                <c:when test="${not empty notice.noticeNum}">${notice.noticeNum}</c:when>
                <c:when test="${not empty param.noticeNum}">${param.noticeNum}</c:when>
                <c:otherwise>0</c:otherwise>
              </c:choose>
            </span>
          </div>

          <div class="nd-meta-item">
            <span class="nd-meta-label">WRITER</span>
            <span class="nd-meta-value">KICK-TREFF 운영팀</span>
          </div>

          <div class="nd-meta-item">
            <span class="nd-meta-label">CREATED</span>
            <span class="nd-meta-value">
              <c:choose>
                <c:when test="${not empty notice.createdAt}">
                  <fmt:formatDate value="${notice.createdAt}" pattern="yyyy.MM.dd HH:mm" />
                </c:when>
                <c:otherwise>2026.05.07 10:00</c:otherwise>
              </c:choose>
            </span>
          </div>

          <div class="nd-meta-item">
            <span class="nd-meta-label">VIEWS</span>
            <span class="nd-meta-value">
              <fmt:formatNumber value="${empty noticeViewCount ? 0 : noticeViewCount}" pattern="#,###" />
            </span>
          </div>
        </div>
      </div>

      <div class="nd-content-box">
        <div class="nd-content-label">공지 내용</div>
        <div class="nd-content">
<c:choose><c:when test="${not empty notice.content}"><c:out value="${notice.content}" /></c:when><c:otherwise>KICK-TREFF를 이용해주시는 회원 여러분께 안내드립니다.

본 영역은 관리자 공지사항의 상세 내용을 표시하는 영역입니다. 실제 DB 연동 후에는 notice.content 값이 이 위치에 출력됩니다.

공지사항 상세 화면은 로그인 여부와 무관하게 접근 가능하며, 댓글 기능은 제공하지 않습니다. 이전/다음 공지 이동 버튼을 통해 공지사항을 연속해서 확인할 수 있습니다.

항상 더 나은 축구 매칭 및 팀 관리 경험을 제공하기 위해 노력하겠습니다.

감사합니다.
KICK-TREFF 운영팀</c:otherwise></c:choose>
        </div>
      </div>

      <c:if test="${not empty notice.updatedAt}">
        <div class="nd-updated">
          <span>LAST UPDATED</span>
          <strong><fmt:formatDate value="${notice.updatedAt}" pattern="yyyy.MM.dd HH:mm" /></strong>
        </div>
      </c:if>
    </article>

    <section class="nd-move-box">
      <c:choose>
        <c:when test="${not empty prevNotice}">
          <a class="nd-move-item" href="${ctx}/com/notice/detail.do?noticeNum=${prevNotice.noticeNum}">
            <span class="nd-move-label">이전 공지</span>
            <strong><c:out value="${prevNotice.title}" /></strong>
          </a>
        </c:when>
        <c:otherwise>
          <div class="nd-move-item disabled">
            <span class="nd-move-label">이전 공지</span>
            <strong>이전 공지가 없습니다</strong>
          </div>
        </c:otherwise>
      </c:choose>

      <c:choose>
        <c:when test="${not empty nextNotice}">
          <a class="nd-move-item" href="${ctx}/com/notice/detail.do?noticeNum=${nextNotice.noticeNum}">
            <span class="nd-move-label">다음 공지</span>
            <strong><c:out value="${nextNotice.title}" /></strong>
          </a>
        </c:when>
        <c:otherwise>
          <div class="nd-move-item disabled">
            <span class="nd-move-label">다음 공지</span>
            <strong>다음 공지가 없습니다</strong>
          </div>
        </c:otherwise>
      </c:choose>
    </section>

    <div class="nd-actions">
      <a class="nd-btn nd-btn-ghost" href="${ctx}/com/notice/list.do">← 목록으로</a>
      <button type="button" class="nd-btn nd-btn-primary" onclick="window.scrollTo({top:0,behavior:'smooth'});">TOP ↑</button>
    </div>

  </main>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
