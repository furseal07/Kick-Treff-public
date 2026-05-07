<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
═══════════════════════════════════════════════════════════════════
  COM-NOTICE-LIST · common/notice/list.jsp
  공지사항 목록 화면 일반 사용자용

  추천 URL:  /com/notice/list.do
  추천 View: /WEB-INF/views/common/notice/list.jsp

  특징:
    - 커뮤니티 목록과 동일한 다크/라임 스타일
    - 좌측 커뮤니티·고객센터 사이드바 포함
    - 비로그인 접근 가능
    - 검색 + 정렬 + 고정 공지 강조 + 페이징
    - 컨트롤러 연동 전에는 샘플 공지 행 출력
    - 컨트롤러에서 requestScope.notices를 넘기면 동적 목록 출력
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="pageTitle" value="공지사항" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss"   value="notice-list.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="currentSearchType" value="${empty param.searchType ? 'both' : param.searchType}" />
<c:set var="currentSort"       value="${empty param.sort ? 'latest' : param.sort}" />
<c:set var="displayCount"      value="${empty totalCount ? (empty notices ? 12 : fn:length(notices)) : totalCount}" />

<div class="nl-page">

  <%-- LEFT SIDEBAR --%>
  <aside class="nl-left" aria-label="커뮤니티 및 고객센터 메뉴">
    <div class="nl-left-section">
      <div class="nl-left-label">게시판</div>
      <a class="nl-left-item" href="${ctx}/community/list.do?category=all">
        <span class="nl-left-icon">📋</span>
        <span class="nl-left-text">자유게시판</span>
        <span class="nl-left-count">247</span>
      </a>
      <a class="nl-left-item" href="${ctx}/community/list.do?category=recruit">
        <span class="nl-left-icon">🙋</span>
        <span class="nl-left-text">팀원 모집</span>
        <span class="nl-left-count">38</span>
      </a>
      <a class="nl-left-item" href="${ctx}/community/list.do?category=info">
        <span class="nl-left-icon">💡</span>
        <span class="nl-left-text">정보</span>
        <span class="nl-left-count">84</span>
      </a>
      <a class="nl-left-item" href="${ctx}/community/list.do?category=review">
        <span class="nl-left-icon">🏆</span>
        <span class="nl-left-text">경기 후기</span>
        <span class="nl-left-count">125</span>
      </a>
    </div>

    <div class="nl-left-divider"></div>

    <div class="nl-left-section">
      <div class="nl-left-label">고객센터</div>
      <a class="nl-left-item on" href="${ctx}/com/notice/list.do">
        <span class="nl-left-icon">📢</span>
        <span class="nl-left-text">공지사항</span>
        <span class="nl-left-count lime"><c:out value="${displayCount}" /></span>
      </a>
      <a class="nl-left-item" href="${ctx}/com/faq/list.do">
        <span class="nl-left-icon">❓</span>
        <span class="nl-left-text">FAQ</span>
      </a>
      <a class="nl-left-item" href="${ctx}/cs/myInquiryList.do">
        <span class="nl-left-icon">💬</span>
        <span class="nl-left-text">1:1 문의</span>
        <span class="nl-left-count">1</span>
      </a>
    </div>

    <div class="nl-left-divider"></div>

    <div class="nl-left-section">
      <div class="nl-left-label">내 활동</div>
      <a class="nl-left-item" href="${ctx}/community/myPosts.do">
        <span class="nl-left-icon">✏️</span>
        <span class="nl-left-text">내가 쓴 글</span>
        <span class="nl-left-count">7</span>
      </a>
      <a class="nl-left-item" href="${ctx}/community/myComments.do">
        <span class="nl-left-icon">💭</span>
        <span class="nl-left-text">내가 쓴 댓글</span>
        <span class="nl-left-count">23</span>
      </a>
    </div>
  </aside>

  <%-- MAIN CONTENT --%>
  <section class="nl-main">

    <div class="nl-topbar">
      <div class="nl-top-left">
        <div class="nl-kicker">COM · CS · NOTICE</div>
        <h1 class="nl-title">공지사항</h1>
        <div class="nl-count">총 <span class="n"><c:out value="${displayCount}" /></span>개의 공지사항</div>
      </div>

      <div class="nl-top-actions">
        <form class="nl-sort-form" method="get" action="${ctx}/com/notice/list.do">
          <input type="hidden" name="searchType" value="${currentSearchType}">
          <input type="hidden" name="keyword" value="${fn:escapeXml(param.keyword)}">
          <select class="nl-sort" name="sort" onchange="this.form.submit()" aria-label="정렬">
            <option value="latest" ${currentSort eq 'latest' ? 'selected' : ''}>최신순</option>
            <option value="views"  ${currentSort eq 'views' ? 'selected' : ''}>조회순</option>
          </select>
        </form>
      </div>
    </div>

    <div class="nl-hero">
      <div>
        <div class="nl-hero-eyebrow">KICK-TREFF OFFICIAL</div>
        <div class="nl-hero-title">NOTICE <span>BOARD</span></div>
        <p class="nl-hero-desc">정책 변경, 시스템 점검, 이벤트 안내 등 서비스 이용에 필요한 주요 공지를 확인하세요.</p>
      </div>
      <div class="nl-hero-mark">📢</div>
    </div>

    <form class="nl-search" method="get" action="${ctx}/com/notice/list.do">
      <input type="hidden" name="sort" value="${currentSort}">
      <select class="nl-search-type" name="searchType" aria-label="검색 범위">
        <option value="both"    ${currentSearchType eq 'both' ? 'selected' : ''}>제목+내용</option>
        <option value="title"   ${currentSearchType eq 'title' ? 'selected' : ''}>제목</option>
        <option value="content" ${currentSearchType eq 'content' ? 'selected' : ''}>내용</option>
      </select>
      <input class="nl-search-input" type="text" name="keyword" placeholder="검색어를 입력하세요" value="${fn:escapeXml(param.keyword)}">
      <button type="submit" class="nl-search-btn">🔍 검색</button>
    </form>

    <div class="nl-table-wrap">
      <table class="nl-table">
        <caption class="sr-only">공지사항 목록</caption>
        <thead>
          <tr>
            <th class="nl-th-num">번호</th>
            <th>제목</th>
            <th class="nl-th-date">작성일</th>
            <th class="nl-th-views">조회</th>
          </tr>
        </thead>
        <tbody>

          <%-- 컨트롤러에서 notices를 넘긴 경우 --%>
          <c:if test="${not empty notices}">
            <c:forEach var="n" items="${notices}">
              <tr class="${n.pinned ? 'pinned' : ''}" onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=${n.noticeNum}'">
                <td class="nl-td-num">
                  <c:choose>
                    <c:when test="${n.pinned}"><span class="nl-pin">공지</span></c:when>
                    <c:otherwise><span class="nl-num"><c:out value="${n.noticeNum}" /></span></c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <div class="nl-title-cell">
                    <c:if test="${n.pinned}"><span class="nl-tag">중요</span></c:if>
                    <span class="nl-notice-title"><c:out value="${n.title}" /></span>
                    <c:if test="${n.newPost}"><span class="nl-new">NEW</span></c:if>
                  </div>
                </td>
                <td class="nl-date"><fmt:formatDate value="${n.createdAt}" pattern="yyyy.MM.dd" /></td>
                <td class="nl-views"><fmt:formatNumber value="${n.viewCount}" pattern="#,###" /></td>
              </tr>
            </c:forEach>
          </c:if>

          <%-- 컨트롤러 연동 전 샘플 행 --%>
          <c:if test="${empty notices}">
            <tr class="pinned" onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=12'">
              <td class="nl-td-num"><span class="nl-pin">공지</span></td>
              <td><div class="nl-title-cell"><span class="nl-tag">중요</span><span class="nl-notice-title">KICK-TREFF 서비스 업데이트 안내 — 티어 시스템 개선</span><span class="nl-new">NEW</span></div></td>
              <td class="nl-date today">2026.05.04</td>
              <td class="nl-views hi">1,284</td>
            </tr>
            <tr class="pinned" onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=11'">
              <td class="nl-td-num"><span class="nl-pin">공지</span></td>
              <td><div class="nl-title-cell"><span class="nl-tag">중요</span><span class="nl-notice-title">비매너 행위 신고 안내 및 제재 기준</span></div></td>
              <td class="nl-date">2026.04.20</td>
              <td class="nl-views">892</td>
            </tr>
            <tr onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=10'">
              <td class="nl-td-num"><span class="nl-num">10</span></td>
              <td><div class="nl-title-cell"><span class="nl-notice-title">심판 계정 배정 구장 확대 안내</span></div></td>
              <td class="nl-date">2026.04.10</td>
              <td class="nl-views">412</td>
            </tr>
            <tr onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=9'">
              <td class="nl-td-num"><span class="nl-num">9</span></td>
              <td><div class="nl-title-cell"><span class="nl-notice-title">5월 연휴 기간 고객센터 운영 시간 안내</span></div></td>
              <td class="nl-date">2026.04.30</td>
              <td class="nl-views">231</td>
            </tr>
            <tr onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=8'">
              <td class="nl-td-num"><span class="nl-num">8</span></td>
              <td><div class="nl-title-cell"><span class="nl-notice-title">매치 확정 알림 발송 기준 변경 안내</span></div></td>
              <td class="nl-date">2026.04.18</td>
              <td class="nl-views">568</td>
            </tr>
            <tr onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=7'">
              <td class="nl-td-num"><span class="nl-num">7</span></td>
              <td><div class="nl-title-cell"><span class="nl-notice-title">포인트 충전 기능 시뮬레이션 이용 안내</span></div></td>
              <td class="nl-date">2026.04.12</td>
              <td class="nl-views">184</td>
            </tr>
            <tr onclick="location.href='${ctx}/com/notice/detail.do?noticeNum=6'">
              <td class="nl-td-num"><span class="nl-num">6</span></td>
              <td><div class="nl-title-cell"><span class="nl-notice-title">클럽 가입 신청 승인/거절 알림 업데이트</span></div></td>
              <td class="nl-date">2026.04.05</td>
              <td class="nl-views">329</td>
            </tr>
          </c:if>
        </tbody>
      </table>
    </div>

    <c:choose>
      <c:when test="${not empty pagingHtml}">
        <div class="nl-pager-wrap">${pagingHtml}</div>
      </c:when>
      <c:otherwise>
        <nav class="nl-pager" aria-label="페이지 이동">
          <button class="nl-page-btn" type="button" disabled>‹</button>
          <button class="nl-page-btn on" type="button">1</button>
          <button class="nl-page-btn" type="button">2</button>
          <button class="nl-page-btn" type="button">3</button>
          <button class="nl-page-btn" type="button">···</button>
          <button class="nl-page-btn" type="button">5</button>
          <button class="nl-page-btn" type="button">›</button>
        </nav>
      </c:otherwise>
    </c:choose>
  </section>

  <%-- RIGHT INFO PANEL --%>
  <aside class="nl-right" aria-label="공지사항 부가 정보">
    <section class="nl-side-block">
      <h2 class="nl-side-title">고객센터</h2>
      <div class="nl-help-card">
        <div class="nl-help-icon">📢</div>
        <div class="nl-help-title">공지 확인 안내</div>
        <p class="nl-help-desc">중요 공지는 목록 상단에 고정됩니다. 서비스 점검과 정책 변경 안내를 먼저 확인하세요.</p>
      </div>
    </section>

    <section class="nl-side-block">
      <h2 class="nl-side-title">빠른 이동</h2>
      <div class="nl-quick-list">
        <a class="nl-quick-item" href="${ctx}/community/list.do">자유게시판 <span>→</span></a>
        <a class="nl-quick-item" href="${ctx}/com/faq/list.do">FAQ <span>→</span></a>
        <a class="nl-quick-item" href="${ctx}/cs/myInquiryList.do">1:1 문의 <span>→</span></a>
      </div>
    </section>

    <section class="nl-side-block">
      <h2 class="nl-side-title">최신 공지</h2>
      <div class="nl-mini-list">
        <a class="nl-mini-item" href="${ctx}/com/notice/detail.do?noticeNum=12"><span class="dot lime"></span><span class="title">티어 시스템 개선 안내</span><span class="date">05.04</span></a>
        <a class="nl-mini-item" href="${ctx}/com/notice/detail.do?noticeNum=11"><span class="dot"></span><span class="title">비매너 신고 제재 기준</span><span class="date">04.20</span></a>
        <a class="nl-mini-item" href="${ctx}/com/notice/detail.do?noticeNum=10"><span class="dot"></span><span class="title">심판 배정 구장 확대</span><span class="date">04.10</span></a>
      </div>
    </section>
  </aside>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
