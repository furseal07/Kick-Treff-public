<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
 
<c:set var="pageTitle" value="공지사항" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss" value="notice-list.css" />


<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="currentSearchType" value="${empty param.searchType ? 'both' : param.searchType}" />
<c:set var="displayCount" value="${empty totalCount ? (empty notices ? 0 : fn:length(notices)) : totalCount}" />
 
<div class="nl-page">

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
      <span class="nl-left-count lime">
        <c:out value="${displayCount}" />
      </span>
    </a>

    <a class="nl-left-item" href="${ctx}/com/faq/list.do">
      <span class="nl-left-icon">❓</span>
      <span class="nl-left-text">FAQ</span>
    </a>

    <a class="nl-left-item" href="${ctx}/com/inquiry/inquiryList.do">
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

  <section class="nl-main">

    <div class="nl-topbar">
      <div class="nl-top-left">
        <div class="nl-kicker">COM · CS · NOTICE</div>
        <h1 class="nl-title">공지사항</h1>
        <div class="nl-count">
          총 <span class="n"><c:out value="${displayCount}" /></span>개의 공지사항
        </div>
      </div>
    </div>

    <div class="nl-hero">
      <div>
        <div class="nl-hero-eyebrow">KICK-TREFF OFFICIAL</div>
        <div class="nl-hero-title">NOTICE <span>BOARD</span></div>
        <p class="nl-hero-desc">
          서비스 이용에 필요한 주요 공지사항을 확인하세요.
        </p>
      </div>
      <div class="nl-hero-mark">📢</div>
    </div>

    <form class="nl-search" method="get" action="${ctx}/com/notice/list.do">
      <select class="nl-search-type" name="searchType">
        <option value="both" ${currentSearchType eq 'both' ? 'selected' : ''}>제목+내용</option>
        <option value="title" ${currentSearchType eq 'title' ? 'selected' : ''}>제목</option>
        <option value="content" ${currentSearchType eq 'content' ? 'selected' : ''}>내용</option>
      </select>
      <input class="nl-search-input" type="text" name="keyword"
             placeholder="검색어를 입력하세요"
             value="${fn:escapeXml(param.keyword)}">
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
          </tr>
        </thead>

        <tbody>
          <c:if test="${not empty notices}">
            <c:forEach var="n" items="${notices}">
              <tr onclick="location.href='${ctx}/com/notice/detail.do?notice_num=${n.notice_num}'">
                <td class="nl-td-num">
                  <span class="nl-num">
                    <c:out value="${n.notice_num}" />
                  </span>
                </td>

                <td>
                  <div class="nl-title-cell">
                    <span class="nl-notice-title">
                      <c:out value="${n.title}" />
                    </span>
                  </div>
                </td>

               <td class="nl-date">
    			<c:out value="${n.created_at}" />
				</td>
              </tr>
            </c:forEach>
          </c:if>

          <c:if test="${empty notices}">
            <tr>
              <td colspan="3" class="nl-empty">
                등록된 공지사항이 없습니다.
              </td>
            </tr>
          </c:if>
        </tbody>
      </table>
    </div>
  <%-- 페이징 --%>
 <div class="anl-pagination">
  ${page}
</div>
    <c:if test="${not empty pagingHtml}">
      <div class="nl-pager-wrap">${pagingHtml}</div>
    </c:if>

  </section>

  <aside class="nl-right" aria-label="공지사항 부가 정보">
    <section class="nl-side-block">
      <h2 class="nl-side-title">고객센터</h2>
      <div class="nl-help-card">
        <div class="nl-help-icon">📢</div>
        <div class="nl-help-title">공지 확인 안내</div>
        <p class="nl-help-desc">
          서비스 점검, 정책 변경, 운영 안내를 확인할 수 있습니다.
        </p>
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
  </aside>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>