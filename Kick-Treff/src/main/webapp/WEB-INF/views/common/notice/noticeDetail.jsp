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
<c:set var="activeNav" value="community" />
<c:set var="pageCss"   value="notice-detail.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="nd-page">

  <%-- LEFT SIDEBAR --%>
  <aside class="nd-left">
    <div class="nd-left-section">
      <div class="nd-left-label">게시판</div>
      <a class="nd-left-item" href="${ctx}/community/list.do">
        <span class="nd-left-icon">📋</span>
        <span class="nd-left-text">자유게시판</span>
        <span class="nd-left-count">247</span>
      </a>
      <a class="nd-left-item" href="${ctx}/community/list.do?category=recruit">
        <span class="nd-left-icon">🙋</span>
        <span class="nd-left-text">팀원 모집</span>
        <span class="nd-left-count">38</span>
      </a>
      <a class="nd-left-item" href="${ctx}/community/list.do?category=info">
        <span class="nd-left-icon">💡</span>
        <span class="nd-left-text">정보</span>
        <span class="nd-left-count">84</span>
      </a>
      <a class="nd-left-item" href="${ctx}/community/list.do?category=review">
        <span class="nd-left-icon">🏆</span>
        <span class="nd-left-text">경기 후기</span>
        <span class="nd-left-count">125</span>
      </a>
    </div>

    <div class="nd-left-divider"></div>

    <div class="nd-left-section">
      <div class="nd-left-label">고객센터</div>
      <a class="nd-left-item on" href="${ctx}/com/notice/list.do">
        <span class="nd-left-icon">📢</span>
        <span class="nd-left-text">공지사항</span>
        <span class="nd-left-count lime">8</span>
      </a>
      <a class="nd-left-item" href="${ctx}/com/faq/list.do">
        <span class="nd-left-icon">❓</span>
        <span class="nd-left-text">FAQ</span>
      </a>
      <a class="nd-left-item" href="${ctx}/user/inquiry/list.do">
        <span class="nd-left-icon">💬</span>
        <span class="nd-left-text">1:1 문의</span>
        <span class="nd-left-count">1</span>
      </a>
    </div>

    <div class="nd-left-divider"></div>

    <div class="nd-left-section">
      <div class="nd-left-label">내 활동</div>
      <a class="nd-left-item" href="${ctx}/user/mypage/posts.do">
        <span class="nd-left-icon">✏️</span>
        <span class="nd-left-text">내가 쓴 글</span>
        <span class="nd-left-count">7</span>
      </a>
      <a class="nd-left-item" href="${ctx}/user/mypage/comments.do">
        <span class="nd-left-icon">💭</span>
        <span class="nd-left-text">내가 쓴 댓글</span>
        <span class="nd-left-count">23</span>
      </a>
    </div>
  </aside>

  <%-- MAIN CONTENT --%>
  <main class="nd-main">

    <div class="nd-breadcrumb">
      <a href="${ctx}/community/list.do">COMMUNITY</a>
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

  <%-- RIGHT PANEL --%>
  <aside class="nd-right">
    <section class="nd-side-section">
      <div class="nd-side-title">NOTICE GUIDE</div>
      <div class="nd-guide-card">
        <div class="nd-guide-icon">📌</div>
        <div class="nd-guide-title">공지사항 안내</div>
        <p>
          서비스 점검, 정책 변경, 이벤트, 관리자 안내 등 플랫폼 이용에 필요한 중요 정보를 제공합니다.
        </p>
      </div>
    </section>

    <section class="nd-side-section">
      <div class="nd-side-title">QUICK LINK</div>
      <div class="nd-quick-list">
        <a class="nd-quick-item" href="${ctx}/com/notice/list.do">
          공지사항 목록 <span>→</span>
        </a>
        <a class="nd-quick-item" href="${ctx}/com/faq/list.do">
          자주 묻는 질문 <span>→</span>
        </a>
        <a class="nd-quick-item" href="${ctx}/user/inquiry/list.do">
          내 문의 내역 <span>→</span>
        </a>
        <a class="nd-quick-item" href="${ctx}/user/inquiry/writeForm.do">
          1:1 문의 작성 <span>→</span>
        </a>
      </div>
    </section>

    <section class="nd-side-section">
      <div class="nd-side-title">RECENT NOTICE</div>
      <div class="nd-mini-list">
        <c:choose>
          <c:when test="${not empty recentNotices}">
            <c:forEach var="r" items="${recentNotices}" end="4">
              <a class="nd-mini-item" href="${ctx}/com/notice/detail.do?noticeNum=${r.noticeNum}">
                <span class="dot lime"></span>
                <span class="title"><c:out value="${r.title}" /></span>
                <span class="date"><fmt:formatDate value="${r.createdAt}" pattern="MM.dd" /></span>
              </a>
            </c:forEach>
          </c:when>
          <c:otherwise>
            <a class="nd-mini-item" href="${ctx}/com/notice/list.do">
              <span class="dot lime"></span>
              <span class="title">2026 시즌 정기전 일정 안내</span>
              <span class="date">05.07</span>
            </a>
            <a class="nd-mini-item" href="${ctx}/com/notice/list.do">
              <span class="dot"></span>
              <span class="title">매너점수 정책 변경 안내</span>
              <span class="date">05.04</span>
            </a>
            <a class="nd-mini-item" href="${ctx}/com/notice/list.do">
              <span class="dot"></span>
              <span class="title">서비스 점검 공지</span>
              <span class="date">04.30</span>
            </a>
          </c:otherwise>
        </c:choose>
      </div>
    </section>
  </aside>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
