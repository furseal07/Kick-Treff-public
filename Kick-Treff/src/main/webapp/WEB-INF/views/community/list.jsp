<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
═══════════════════════════════════════════════════════════════════
  USR-COMU-01 · community/list.jsp
  자유게시판 목록 화면

  추천 URL:  /community/list.do
  추천 View: /WEB-INF/views/community/list.jsp

  컨트롤러 연동 전에는 하드코딩 샘플 행이 출력된다.
  컨트롤러에서 requestScope.postList를 넘기면 동적 목록으로 출력된다.
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="pageTitle" value="커뮤니티" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss" value="community.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="currentCategory" value="${empty param.category ? 'all' : param.category}" />
<c:set var="currentSort" value="${empty param.sort ? 'latest' : param.sort}" />
<c:set var="currentKeyfield" value="${empty param.keyfield ? 'title' : param.keyfield}" />
<c:set var="displayCount" value="${empty totalCount ? (empty postList ? 247 : fn:length(postList)) : totalCount}" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/pages/paging-util.css">
<div class="cm-page">
<c:if test="${not empty sessionScope.resultMsg}">
<script>
    alert('${sessionScope.resultMsg}');
</script>
<c:remove var="resultMsg" scope="session"/>
</c:if>
  <%-- LEFT CATEGORY NAV --%>
  <aside class="cm-left" aria-label="커뮤니티 메뉴">
    <div class="cm-left-section">
      <div class="cm-left-label">게시판</div>
      <a class="cm-left-item ${currentCategory eq 'all' ? 'on' : ''}" href="${ctx}/community/list.do?category=all">
        <span class="cm-left-icon">📋</span>
        <span class="cm-left-text">자유게시판</span>
        <span class="cm-left-count">247</span>
      </a>
      <a class="cm-left-item ${currentCategory eq 'recruit' ? 'on' : ''}" href="${ctx}/community/list.do?category=recruit">
        <span class="cm-left-icon">🙋</span>
        <span class="cm-left-text">팀원 모집</span>
        <span class="cm-left-count">38</span>
      </a>
      <a class="cm-left-item ${currentCategory eq 'info' ? 'on' : ''}" href="${ctx}/community/list.do?category=info">
        <span class="cm-left-icon">💡</span>
        <span class="cm-left-text">정보</span>
        <span class="cm-left-count">84</span>
      </a>
      <a class="cm-left-item ${currentCategory eq 'review' ? 'on' : ''}" href="${ctx}/community/list.do?category=review">
        <span class="cm-left-icon">🏆</span>
        <span class="cm-left-text">경기 후기</span>
        <span class="cm-left-count">125</span>
      </a>
    </div>

    <div class="cm-left-divider"></div>

    <div class="cm-left-section">
      <div class="cm-left-label">고객센터</div>
      <a class="cm-left-item" href="${ctx}/cs/noticeList.do">
        <span class="cm-left-icon">📢</span>
        <span class="cm-left-text">공지사항</span>
        <span class="cm-left-count">12</span>
      </a>
      <a class="cm-left-item" href="${ctx}/cs/faq.do">
        <span class="cm-left-icon">❓</span>
        <span class="cm-left-text">FAQ</span>
      </a>
      <a class="cm-left-item" href="${ctx}/cs/myInquiryList.do">
        <span class="cm-left-icon">💬</span>
        <span class="cm-left-text">1:1 문의</span>
        <span class="cm-left-count lime">1</span>
      </a>
    </div>

    <div class="cm-left-divider"></div>

    <div class="cm-left-section">
      <div class="cm-left-label">내 활동</div>
      <a class="cm-left-item" href="${ctx}/community/myPosts.do">
        <span class="cm-left-icon">✏️</span>
        <span class="cm-left-text">내가 쓴 글</span>
        <span class="cm-left-count">7</span>
      </a>
      <a class="cm-left-item" href="${ctx}/community/myComments.do">
        <span class="cm-left-icon">💭</span>
        <span class="cm-left-text">내가 쓴 댓글</span>
        <span class="cm-left-count">23</span>
      </a>
    </div>
  </aside>

  <%-- MAIN LIST --%>
  <section class="cm-main">

    <div class="cm-topbar">
      <div class="cm-top-left">
        <div class="cm-kicker">USR · COMU · BOARD</div>
        <h1 class="cm-title">
          <c:choose>
            <c:when test="${currentCategory eq 'recruit'}">팀원 모집</c:when>
            <c:when test="${currentCategory eq 'info'}">정보 게시판</c:when>
            <c:when test="${currentCategory eq 'review'}">경기 후기</c:when>
            <c:otherwise>자유게시판</c:otherwise>
          </c:choose>
        </h1>
        <div class="cm-count">총 <span class="n"><c:out value="${displayCount}" /></span>개의 게시글</div>
      </div>

      <div class="cm-top-actions">
        <form class="cm-sort-form" action="${ctx}/community/list.do" method="get">
          <input type="hidden" name="category" value="${currentCategory}">
          <input type="hidden" name="keyfield" value="${currentKeyfield}">
          <input type="hidden" name="keyword" value="${fn:escapeXml(param.keyword)}">
          <select class="cm-sort" name="sort" onchange="this.form.submit()" aria-label="정렬">
            <option value="latest"  ${currentSort eq 'latest' ? 'selected' : ''}>최신순</option>
            <option value="views"   ${currentSort eq 'views' ? 'selected' : ''}>조회수순</option>
            <option value="comment" ${currentSort eq 'comment' ? 'selected' : ''}>댓글순</option>
          </select>
        </form>
        <a class="cm-btn-write" href="${ctx}/com/community/writeForm.do">+ 글쓰기</a>
      </div>
    </div>

   <form class="cm-search" action="${ctx}/com/community/list.do" method="get">
  <input type="hidden" name="category" value="${currentCategory}">
  <input type="hidden" name="sort" value="${currentSort}">

  <select class="cm-search-select" name="keyfield" aria-label="검색 범위">
    <option value="title"  ${currentKeyfield eq 'title' ? 'selected' : ''}>제목</option>
    <option value="writer" ${currentKeyfield eq 'writer' ? 'selected' : ''}>작성자</option>
    <option value="all"    ${currentKeyfield eq 'all' ? 'selected' : ''}>제목+작성자</option>
  </select>

  <div class="cm-search-divider"></div>

  <input class="cm-search-input" type="text" name="keyword"
         value="${fn:escapeXml(param.keyword)}"
         placeholder="제목, 작성자 닉네임으로 검색하세요">

  <button class="cm-search-btn" type="submit">🔍 검색</button>
</form>
    <div class="cm-tabs" role="tablist" aria-label="게시글 카테고리">
     <a class="cm-tab ${currentCategory eq 'all' ? 'on' : ''}"
   href="${ctx}/com/community/list.do?category=all">전체</a>
   
   		<a class="cm-tab ${currentCategory eq '0' ? 'on' : ''}"
  			 href="${ctx}/com/community/list.do?category=0">자유</a>

		<a class="cm-tab ${currentCategory eq '1' ? 'on' : ''}"
		   href="${ctx}/com/community/list.do?category=1">🙋 팀원 모집</a>
		
		<a class="cm-tab ${currentCategory eq '2' ? 'on' : ''}"
		   href="${ctx}/com/community/list.do?category=2">💡 정보</a>
		
		<a class="cm-tab ${currentCategory eq '3' ? 'on' : ''}"
		   href="${ctx}/com/community/list.do?category=3">🏆 경기 후기</a>
    </div>

    <div class="cm-table-wrap">
      <table class="cm-table">
        <caption class="sr-only">커뮤니티 게시글 목록</caption>
        <thead>
          <tr>
            <th class="cm-th-num">번호</th>
            <th class="cm-th-cat">카테고리</th>
            <th>제목</th>
            <th class="cm-th-author">작성자</th>
            <th class="cm-th-cnt">조회</th>
          
            <th class="cm-th-date">날짜</th>
          </tr>
        </thead>
        <tbody>

          <%-- 컨트롤러에서 postList를 넘긴 경우 --%>
          <c:if test="${not empty postList}">
            <c:forEach var="post" items="${postList}" varStatus="st">
              <tr onclick="location.href='${ctx}/com/community/detail.do?board_num=${post.board_num}'">
                <td class="cm-td-num"><span class="cm-post-num"><c:out value="${post.board_num}" /></span></td>
                <td>
			  	  <c:choose>
			        <c:when test="${post.category == 0}">
			            <span class="cm-cat cm-cat-free">자유</span>
			        </c:when>
			        <c:when test="${post.category == 1}">
			            <span class="cm-cat cm-cat-recruit">팀원 모집</span>
			        </c:when>
			        <c:when test="${post.category == 2}">
			            <span class="cm-cat cm-cat-info">정보</span>
			        </c:when>
			        <c:when test="${post.category == 3}">
			            <span class="cm-cat cm-cat-review">경기 후기</span>
			        </c:when>
			        <c:otherwise>
			            <span class="cm-cat cm-cat-free">자유</span>
			        </c:otherwise>
			    </c:choose>
				</td>
                <td>
                  <div class="cm-title-cell">
                    <span class="cm-post-title"><c:out value="${post.title}" /></span>
  
                  </div>
                </td>
                <td>
                  <div class="cm-author">
                   
                    <span class="cm-author-name"><c:out value="${post.nickname}" /></span>
                  </div>
                </td>
                <td class="cm-cnt"><c:out value="${post.view_count}" /></td>
               
                <td class="cm-date"><fmt:formatDate value="${post.created_at}" pattern="MM.dd" /></td>
              </tr>
            </c:forEach>
          </c:if>

          <%-- 컨트롤러 연동 전 샘플 행 --%>
          <c:if test="${empty postList}">
            <tr class="notice" onclick="location.href='${ctx}/community/detail.do?boardNum=9002'">
              <td class="cm-td-num"><span class="cm-pin">공지</span></td>
              <td><span class="cm-cat cm-cat-notice">공지사항</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">KICK-TREFF 서비스 업데이트 안내 — 티어 시스템 개선</span><span class="cm-new">NEW</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av admin">관</span><span class="cm-author-name admin">관리자</span></div></td>
              <td class="cm-cnt">1,284</td><td class="cm-cnt">0</td><td class="cm-date today">05.04</td>
            </tr>
            <tr class="notice" onclick="location.href='${ctx}/community/detail.do?boardNum=9001'">
              <td class="cm-td-num"><span class="cm-pin">공지</span></td>
              <td><span class="cm-cat cm-cat-notice">공지사항</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">비매너 행위 신고 안내 및 제재 기준</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av admin">관</span><span class="cm-author-name admin">관리자</span></div></td>
              <td class="cm-cnt">892</td><td class="cm-cnt">0</td><td class="cm-date">04.20</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=247'">
              <td class="cm-td-num"><span class="cm-post-num">247</span></td>
              <td><span class="cm-cat cm-cat-recruit">팀원 모집</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">서울 강남) 풋살 5v5 팀원 모집합니다 — GK/FW 포지션 급구</span><span class="cm-new">NEW</span><span class="cm-img">📷</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av lime">김</span><span class="cm-author-name">번개킥김태양</span></div></td>
              <td class="cm-cnt hi">142</td><td class="cm-cnt hi">8</td><td class="cm-date today">오늘</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=246'">
              <td class="cm-td-num"><span class="cm-post-num">246</span></td>
              <td><span class="cm-cat cm-cat-review">경기 후기</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">서울FC vs 강남UTD 친선전 후기 — 3:1로 승리했습니다!</span><span class="cm-hot">HOT</span><span class="cm-img">📷</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av lime">최</span><span class="cm-author-name">축구왕최강자</span></div></td>
              <td class="cm-cnt hi">384</td><td class="cm-cnt hi">24</td><td class="cm-date today">오늘</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=245'">
              <td class="cm-td-num"><span class="cm-post-num">245</span></td>
              <td><span class="cm-cat cm-cat-info">정보</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">아마추어 축구 심판 규칙 변경 사항 정리 (2026 개정판)</span><span class="cm-new">NEW</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av">정</span><span class="cm-author-name">정중앙정가운데</span></div></td>
              <td class="cm-cnt">218</td><td class="cm-cnt">12</td><td class="cm-date today">오늘</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=244'">
              <td class="cm-td-num"><span class="cm-post-num">244</span></td>
              <td><span class="cm-cat cm-cat-recruit">팀원 모집</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">경기 성남시) 주말 11v11 축구팀 DF/MF 2명 모집 — Silver 이상</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av">이</span><span class="cm-author-name">스트라이커이동국</span></div></td>
              <td class="cm-cnt">97</td><td class="cm-cnt">5</td><td class="cm-date">05.03</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=243'">
              <td class="cm-td-num"><span class="cm-post-num">243</span></td>
              <td><span class="cm-cat cm-cat-all">자유</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">처음 가입했는데 팀 가입 신청은 어떻게 하나요?</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av">홍</span><span class="cm-author-name">풋볼신입홍길동</span></div></td>
              <td class="cm-cnt">63</td><td class="cm-cnt hi">9</td><td class="cm-date">05.03</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=242'">
              <td class="cm-td-num"><span class="cm-post-num">242</span></td>
              <td><span class="cm-cat cm-cat-review">경기 후기</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">생애 첫 아마추어 리그 경기 — 비록 졌지만 너무 재밌었어요</span><span class="cm-img">📷</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av">박</span><span class="cm-author-name">골든슈박지성</span></div></td>
              <td class="cm-cnt">176</td><td class="cm-cnt">16</td><td class="cm-date">05.02</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=241'">
              <td class="cm-td-num"><span class="cm-post-num">241</span></td>
              <td><span class="cm-cat cm-cat-info">정보</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">티어 점수 계산 방식 공유 — 골 x3 + 어시 x2 + 승리 +10</span><span class="cm-hot">HOT</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av">한</span><span class="cm-author-name">한방한방지성</span></div></td>
              <td class="cm-cnt hi">521</td><td class="cm-cnt">31</td><td class="cm-date">05.02</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=240'">
              <td class="cm-td-num"><span class="cm-post-num">240</span></td>
              <td><span class="cm-cat cm-cat-recruit">팀원 모집</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">서울 마포구) 주중 저녁 풋살 정기 팀 — 매주 화/목 20시</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av">오</span><span class="cm-author-name">오른발오상진</span></div></td>
              <td class="cm-cnt">88</td><td class="cm-cnt">3</td><td class="cm-date">05.01</td>
            </tr>
            <tr onclick="location.href='${ctx}/community/detail.do?boardNum=239'">
              <td class="cm-td-num"><span class="cm-post-num">239</span></td>
              <td><span class="cm-cat cm-cat-all">자유</span></td>
              <td><div class="cm-title-cell"><span class="cm-post-title">드디어 Silver 티어 달성했습니다!! 감사해요</span><span class="cm-img">📷</span></div></td>
              <td><div class="cm-author"><span class="cm-author-av">남</span><span class="cm-author-name">남다른남도철</span></div></td>
              <td class="cm-cnt">134</td><td class="cm-cnt">22</td><td class="cm-date">05.01</td>
            </tr>
          </c:if>
        </tbody>
      </table>
    </div>

    <c:if test="${not empty postList and empty pagingHtml}">
      <div class="cm-empty-note">페이징 HTML이 아직 전달되지 않았습니다.</div>
    </c:if>

    <c:choose>
      <c:when test="${not empty pagingHtml}">
        <div class="cm-pager-wrap">${pagingHtml}</div>
      </c:when>
      <c:otherwise>
        <nav class="cm-pager" aria-label="페이지 이동">
          <button class="cm-page-btn" type="button" disabled>‹</button>
          <button class="cm-page-btn on" type="button">1</button>
          <button class="cm-page-btn" type="button">2</button>
          <button class="cm-page-btn" type="button">3</button>
          <button class="cm-page-btn" type="button">···</button>
          <button class="cm-page-btn" type="button">18</button>
          <button class="cm-page-btn" type="button">›</button>
        </nav>
      </c:otherwise>
    </c:choose>
  </section>

  <%-- RIGHT PANEL --%>
  <aside class="cm-right" aria-label="커뮤니티 부가 정보">
    <a class="cm-write-large" href="${ctx}/community/writeForm.do">✏ 글쓰기</a>

    <section class="cm-side-block">
      <h2 class="cm-side-title">인기 게시글</h2>
      <div class="cm-hot-list">
        <a class="cm-hot-item" href="${ctx}/community/detail.do?boardNum=241">
          <span class="cm-hot-rank top">1</span>
          <span class="cm-hot-body"><span class="cm-hot-title">티어 점수 계산 방식 공유</span><span class="cm-hot-meta"><span class="cm-cat cm-cat-info mini">정보</span> 👁 521 · 💬 31</span></span>
        </a>
        <a class="cm-hot-item" href="${ctx}/community/detail.do?boardNum=237">
          <span class="cm-hot-rank top">2</span>
          <span class="cm-hot-body"><span class="cm-hot-title">서울 공용 풋살장 예약 팁 정리</span><span class="cm-hot-meta"><span class="cm-cat cm-cat-info mini">정보</span> 👁 673 · 💬 18</span></span>
        </a>
        <a class="cm-hot-item" href="${ctx}/community/detail.do?boardNum=246">
          <span class="cm-hot-rank top">3</span>
          <span class="cm-hot-body"><span class="cm-hot-title">서울FC vs 강남UTD 친선전 후기</span><span class="cm-hot-meta"><span class="cm-cat cm-cat-review mini">후기</span> 👁 384 · 💬 24</span></span>
        </a>
        <a class="cm-hot-item" href="${ctx}/community/detail.do?boardNum=239">
          <span class="cm-hot-rank">4</span>
          <span class="cm-hot-body"><span class="cm-hot-title">드디어 Silver 티어 달성했습니다!!</span><span class="cm-hot-meta"><span class="cm-cat cm-cat-all mini">자유</span> 👁 134 · 💬 22</span></span>
        </a>
        <a class="cm-hot-item" href="${ctx}/community/detail.do?boardNum=245">
          <span class="cm-hot-rank">5</span>
          <span class="cm-hot-body"><span class="cm-hot-title">아마추어 축구 심판 규칙 변경 사항</span><span class="cm-hot-meta"><span class="cm-cat cm-cat-info mini">정보</span> 👁 218 · 💬 12</span></span>
        </a>
      </div>
    </section>

    <section class="cm-side-block">
      <h2 class="cm-side-title">공지사항</h2>
      <div class="cm-notice-card">
        <div class="cm-notice-head"><span>최신 공지</span><a href="${ctx}/cs/noticeList.do">전체 보기 →</a></div>
        <a class="cm-notice-item" href="${ctx}/cs/noticeDetail.do?notice_num=1"><span class="dot lime"></span><span class="title">서비스 업데이트 — 티어 시스템 개선</span><span class="date">05.04</span></a>
        <a class="cm-notice-item" href="${ctx}/cs/noticeDetail.do?notice_num=2"><span class="dot"></span><span class="title">비매너 행위 신고 안내 및 제재 기준</span><span class="date">04.20</span></a>
        <a class="cm-notice-item" href="${ctx}/cs/noticeDetail.do?notice_num=3"><span class="dot"></span><span class="title">심판 계정 배정 구장 확대 안내</span><span class="date">04.10</span></a>
      </div>
    </section>

    <section class="cm-side-block">
      <h2 class="cm-side-title">팀원 모집 급구</h2>
      <div class="cm-recruit-list">
        <a class="cm-recruit-item" href="${ctx}/community/detail.do?boardNum=247">
          <span class="cm-recruit-cat">🙋 팀원 모집 · 서울 강남구</span>
          <span class="cm-recruit-title">풋살 5v5 팀원 모집 — GK/FW 포지션 급구</span>
          <span class="cm-recruit-meta">번개킥김태양 · 👁 142 · 💬 8</span>
        </a>
        <a class="cm-recruit-item" href="${ctx}/community/detail.do?boardNum=244">
          <span class="cm-recruit-cat">🙋 팀원 모집 · 경기 성남시</span>
          <span class="cm-recruit-title">주말 11v11 축구팀 DF/MF 2명 — Silver 이상</span>
          <span class="cm-recruit-meta">스트라이커이동국 · 👁 97 · 💬 5</span>
        </a>
        <a class="cm-recruit-item" href="${ctx}/community/detail.do?boardNum=240">
          <span class="cm-recruit-cat">🙋 팀원 모집 · 서울 마포구</span>
          <span class="cm-recruit-title">주중 저녁 풋살 정기 팀 — 매주 화/목 20시</span>
          <span class="cm-recruit-meta">오른발오상진 · 👁 88 · 💬 3</span>
        </a>
      </div>
    </section>
  </aside>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
