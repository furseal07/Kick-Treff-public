<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   USR-CS-INQUIRY-LIST · cs/myInquiryList.jsp
   내 1:1 문의 목록 (일반 사용자용)

   URL 예시:
     /cs/myInquiryList.do

   기대 데이터:
     requestScope.list 또는 requestScope.inquiries
       - inquiry_num
       - title
       - status      1=답변대기/처리중, 2=답변완료
       - created_at

   선택 데이터:
     totalCount, pendingCount, completedCount, pagingHtml
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="내 문의 내역" />
<c:set var="activeNav"  value="community" />
<c:set var="hasSidebar" value="true" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="cs-my" />
<c:set var="pageCss"    value="my-inquiry-list.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="inquiryList" value="${not empty inquiries ? inquiries : list}" />
<c:set var="displayTotal" value="${not empty totalCount ? totalCount : fn:length(inquiryList)}" />

<section class="mi-page">

  <%-- 상단 헤더 --%>
  <div class="mi-hero">
    <div class="mi-hero-left">
      <div class="mi-eyebrow">USR · CS · INQUIRY</div>
      <h1 class="mi-title">MY <span>INQUIRIES</span></h1>
      <p class="mi-desc">
        내가 접수한 1:1 문의 내역과 답변 상태를 확인하세요.
        답변이 완료된 문의는 상세 페이지에서 관리자 답변을 확인할 수 있습니다.
      </p>
    </div>
    <div class="mi-hero-right">
      <div class="mi-hero-stat">
        <div class="mi-hero-num"><c:out value="${displayTotal}" /></div>
        <div class="mi-hero-label">TOTAL</div>
      </div>
    </div>
  </div>

  <%-- 요약 카드 --%>
  <div class="mi-summary-grid">
    <div class="mi-summary-card">
      <div class="mi-summary-icon">📨</div>
      <div>
        <div class="mi-summary-label">전체 문의</div>
        <div class="mi-summary-value"><c:out value="${displayTotal}" /></div>
      </div>
    </div>
    <div class="mi-summary-card">
      <div class="mi-summary-icon amber">⏳</div>
      <div>
        <div class="mi-summary-label">답변 대기</div>
        <div class="mi-summary-value amber">
          <c:choose>
            <c:when test="${not empty pendingCount}"><c:out value="${pendingCount}" /></c:when>
            <c:otherwise>-</c:otherwise>
          </c:choose>
        </div>
      </div>
    </div>
    <div class="mi-summary-card">
      <div class="mi-summary-icon lime">✓</div>
      <div>
        <div class="mi-summary-label">답변 완료</div>
        <div class="mi-summary-value lime">
          <c:choose>
            <c:when test="${not empty completedCount}"><c:out value="${completedCount}" /></c:when>
            <c:otherwise>-</c:otherwise>
          </c:choose>
        </div>
      </div>
    </div>
  </div>

  <%-- 본문 2컬럼 --%>
  <div class="mi-content-grid">

    <%-- 좌측: 문의 목록 --%>
    <div class="mi-main-panel">

      <div class="mi-toolbar">
        <div>
          <div class="mi-panel-title">INQUIRY LIST</div>
          <div class="mi-panel-sub">최신 문의부터 순서대로 표시됩니다</div>
        </div>

        <a class="mi-write-btn" href="${ctx}/com/inquiry/inquiryWriteForm.do">
          <span>＋</span> 문의하기
        </a>
      </div>

      <%-- 검색/필터 --%>
      <form class="mi-filter" method="get" action="${ctx}/cs/myInquiryList.do">
        <select class="mi-filter-select" name="status">
          <option value="" ${empty param.status ? 'selected' : ''}>전체 상태</option>
          <option value="1" ${param.status eq '1' ? 'selected' : ''}>답변 대기</option>
          <option value="2" ${param.status eq '2' ? 'selected' : ''}>답변 완료</option>
        </select>
        <select class="mi-filter-select" name="searchType">
          <option value="title" ${param.searchType eq 'title' ? 'selected' : ''}>제목</option>
          <option value="content" ${param.searchType eq 'content' ? 'selected' : ''}>내용</option>
          <option value="both" ${param.searchType eq 'both' ? 'selected' : ''}>제목+내용</option>
        </select>
        <input class="mi-filter-input"
               type="text"
               name="keyword"
               placeholder="검색어를 입력하세요"
               value="${param.keyword}">
        <button class="mi-filter-btn" type="submit">검색</button>
      </form>

      <%-- 상태 탭 --%>
      <div class="mi-tabs">
        <a class="mi-tab ${empty param.status ? 'on' : ''}" href="${ctx}/cs/myInquiryList.do">전체</a>
        <a class="mi-tab ${param.status eq '1' ? 'on' : ''}" href="${ctx}/cs/myInquiryList.do?status=1">답변 대기</a>
        <a class="mi-tab ${param.status eq '2' ? 'on' : ''}" href="${ctx}/cs/myInquiryList.do?status=2">답변 완료</a>
      </div>

      <%-- 목록 --%>
      <div class="mi-table-wrap">
        <table class="mi-table">
          <thead>
            <tr>
              <th class="mi-th-num">NO.</th>
              <th class="mi-th-type">유형</th>
              <th>제목</th>
              <th class="mi-th-date">작성일</th>
              <th class="mi-th-status">상태</th>
            </tr>
          </thead>
          <tbody>
            <c:choose>
              <c:when test="${empty inquiryList}">
                <tr>
                  <td colspan="5">
                    <div class="mi-empty">
                      <div class="mi-empty-icon">💬</div>
                      <div class="mi-empty-title">문의 내역이 없습니다</div>
                      <div class="mi-empty-desc">서비스 이용 중 궁금한 점이 있다면 1:1 문의를 남겨주세요.</div>
                      <a class="mi-empty-btn" href="${ctx}/cs/inquiryWriteForm.do">문의 작성하기</a>
                    </div>
                  </td>
                </tr>
              </c:when>
              <c:otherwise>
                <c:forEach var="inquiry" items="${inquiryList}" varStatus="st">
                  <tr onclick="location.href='${ctx}/cs/myInquiryDetail.do?inquiry_num=${inquiry.inquiry_num}'">
                    <td class="mi-td-num">
                      <span class="mi-num"><c:out value="${inquiry.inquiry_num}" /></span>
                    </td>
                    <td>
                      <span class="mi-type-badge">1:1 문의</span>
                    </td>
                    <td>
                      <div class="mi-title-cell">
                        <c:if test="${inquiry.status == 2 or inquiry.status eq '2'}">
                          <span class="mi-dot done"></span>
                        </c:if>
                        <c:if test="${not (inquiry.status == 2 or inquiry.status eq '2')}">
                          <span class="mi-dot wait"></span>
                        </c:if>
                        <a class="mi-inquiry-title"
                           href="${ctx}/cs/myInquiryDetail.do?inquiry_num=${inquiry.inquiry_num}">
                          <c:out value="${inquiry.title}" />
                        </a>
                      </div>
                    </td>
                    <td class="mi-date">
                      <c:out value="${inquiry.created_at}" />
                    </td>
                    <td class="mi-status-cell">
                      <c:choose>
                        <c:when test="${inquiry.status == 2 or inquiry.status eq '2'}">
                          <span class="mi-status completed"><span></span>답변 완료</span>
                        </c:when>
                        <c:otherwise>
                          <span class="mi-status waiting"><span></span>답변 대기</span>
                        </c:otherwise>
                      </c:choose>
                    </td>
                  </tr>
                </c:forEach>
              </c:otherwise>
            </c:choose>
          </tbody>
        </table>
      </div>

      <%-- 페이징 --%>
      <c:choose>
        <c:when test="${not empty pagingHtml}">
          <div class="mi-pager-wrap">${pagingHtml}</div>
        </c:when>
        <c:otherwise>
          <div class="mi-pager">
            <a class="mi-page-btn disabled" href="#" aria-label="이전">‹</a>
            <a class="mi-page-btn on" href="#">1</a>
            <a class="mi-page-btn" href="#">2</a>
            <a class="mi-page-btn" href="#">3</a>
            <a class="mi-page-btn" href="#" aria-label="다음">›</a>
          </div>
        </c:otherwise>
      </c:choose>
    </div>

    <%-- 우측: 안내 패널 --%>
    <aside class="mi-side-panel">

      <section class="mi-side-block">
        <div class="mi-side-title">QUICK ACTION</div>
        <a class="mi-big-action" href="${ctx}/cs/inquiryWriteForm.do">
          <span class="mi-big-icon">✍</span>
          <span>
            <strong>새 문의 작성</strong>
            <em>계정, 경기, 버그, 기타 문의 접수</em>
          </span>
        </a>
      </section>

      <section class="mi-side-block">
        <div class="mi-side-title">STATUS GUIDE</div>
        <div class="mi-guide-list">
          <div class="mi-guide-item">
            <span class="mi-guide-dot waiting"></span>
            <div>
              <strong>답변 대기</strong>
              <p>관리자가 문의 내용을 확인 중입니다.</p>
            </div>
          </div>
          <div class="mi-guide-item">
            <span class="mi-guide-dot completed"></span>
            <div>
              <strong>답변 완료</strong>
              <p>상세 페이지에서 관리자 답변을 확인할 수 있습니다.</p>
            </div>
          </div>
        </div>
      </section>

      <section class="mi-side-block">
        <div class="mi-side-title">HELP CENTER</div>
        <div class="mi-link-list">
          <a href="${ctx}/com/notice/list.do">공지사항 <span>→</span></a>
          <a href="${ctx}/cs/faq">FAQ <span>→</span></a>
          <a href="${ctx}/cs/inquiryWriteForm.do">1:1 문의하기 <span>→</span></a>
        </div>
      </section>

      <section class="mi-side-block mi-note-box">
        <div class="mi-note-icon">ⓘ</div>
        <div class="mi-note-title">문의 작성 전 확인</div>
        <p>
          오류 화면, 결제 내역, 경기 정보처럼 확인이 필요한 내용은
          제목과 본문에 최대한 자세히 적어주면 더 빠르게 답변받을 수 있습니다.
        </p>
      </section>

    </aside>

  </div>
</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
