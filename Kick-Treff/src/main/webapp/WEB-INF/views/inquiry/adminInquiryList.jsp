<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   ADM-CS-INQUIRY-LIST · cs/adminInquiryList.jsp
   관리자 문의 목록 페이지

   URL 예시:
     /admin/inquiryList.do

   기대 request attribute:
     list 또는 inquiryList : 문의 목록
     totalCount           : 전체 문의 수
     pendingCount         : 답변 대기 수
     completedCount       : 답변 완료 수
     deletedCount         : 삭제/숨김 수(optional)
     pagingHtml           : 페이징 HTML(optional)

   기존 VO 호환 필드:
     inquiry.inquiry_num
     inquiry.user_num
     inquiry.title
     inquiry.status       : 1=답변대기, 2=답변완료, 3=삭제/숨김
     inquiry.created_at
     inquiry.answered_at 또는 inquiry.answer_at
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="관리자 문의 목록" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="adm-inquiry" />
<c:set var="pageCss"    value="admin-inquiry-list.css" />

<c:set var="inquiries" value="${not empty inquiryList ? inquiryList : list}" />
<c:set var="listCount" value="${empty inquiries ? 0 : fn:length(inquiries)}" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="ail-header">
  <div class="ail-header-left">
    <div class="pg-eyebrow">ADM · CS · INQUIRY</div>
    <h1 class="pg-title">INQUIRY <span class="invert">MANAGEMENT</span></h1>
    <p class="pg-desc">
      사용자가 작성한 1:1 문의를 확인하고 답변 상태를 관리합니다.
      답변 대기 문의를 우선적으로 처리하세요.
    </p>
  </div>

  <div class="ail-header-actions">
    <a class="ail-btn-ghost" href="${ctx}/admin/dashboard.do">관리자 홈</a>
    <a class="ail-btn-primary" href="${ctx}/admin/inquiryList.do?status=1">
      <span class="plus">!</span> 미답변 보기
    </a>
  </div>
</section>

<section class="ail-stats" aria-label="문의 처리 현황">
  <div class="ail-stat-card lime">
    <div>
      <div class="ail-stat-label">Pending</div>
      <div class="ail-stat-sub">답변 대기</div>
    </div>
    <div class="ail-stat-value">
      <c:choose>
        <c:when test="${not empty pendingCount}">${pendingCount}</c:when>
        <c:otherwise>-</c:otherwise>
      </c:choose>
    </div>
  </div>

  <div class="ail-stat-card">
    <div>
      <div class="ail-stat-label">Completed</div>
      <div class="ail-stat-sub">답변 완료</div>
    </div>
    <div class="ail-stat-value">
      <c:choose>
        <c:when test="${not empty completedCount}">${completedCount}</c:when>
        <c:otherwise>-</c:otherwise>
      </c:choose>
    </div>
  </div>

  <div class="ail-stat-card muted">
    <div>
      <div class="ail-stat-label">Total</div>
      <div class="ail-stat-sub">전체 문의</div>
    </div>
    <div class="ail-stat-value">
      <c:choose>
        <c:when test="${not empty totalCount}">${totalCount}</c:when>
        <c:otherwise>${listCount}</c:otherwise>
      </c:choose>
    </div>
  </div>

  <div class="ail-stat-card danger">
    <div>
      <div class="ail-stat-label">Deleted</div>
      <div class="ail-stat-sub">삭제/숨김</div>
    </div>
    <div class="ail-stat-value">
      <c:choose>
        <c:when test="${not empty deletedCount}">${deletedCount}</c:when>
        <c:otherwise>-</c:otherwise>
      </c:choose>
    </div>
  </div>
</section>

<section class="ail-panel">
  <div class="ail-panel-head">
    <div>
      <div class="ail-panel-title">Inquiry List</div>
      <div class="ail-panel-desc">문의 제목을 클릭하면 상세 및 답변 작성 화면으로 이동합니다.</div>
    </div>
    <div class="ail-panel-badge">ADMIN ONLY</div>
  </div>

  <form class="ail-controls" method="get" action="${ctx}/admin/inquiryList.do">
    <div class="ail-search">
      <select class="ail-search-type" name="searchType" aria-label="검색 조건">
        <option value="title" ${param.searchType eq 'title' ? 'selected' : ''}>제목</option>
        <option value="user" ${param.searchType eq 'user' ? 'selected' : ''}>회원번호</option>
        <option value="both" ${param.searchType eq 'both' ? 'selected' : ''}>제목+내용</option>
      </select>
      <input class="ail-search-input"
             type="text"
             name="keyword"
             value="${param.keyword}"
             placeholder="검색어를 입력하세요">
      <button class="ail-search-btn" type="submit">검색</button>
    </div>

    <select class="ail-filter" name="status" aria-label="상태 필터" onchange="this.form.submit()">
      <option value=""  ${empty param.status ? 'selected' : ''}>전체 상태</option>
      <option value="1" ${param.status eq '1' ? 'selected' : ''}>답변대기</option>
      <option value="2" ${param.status eq '2' ? 'selected' : ''}>답변완료</option>
      <option value="3" ${param.status eq '3' ? 'selected' : ''}>삭제됨</option>
    </select>

    <select class="ail-filter" name="sort" aria-label="정렬" onchange="this.form.submit()">
      <option value="latest" ${empty param.sort or param.sort eq 'latest' ? 'selected' : ''}>최신순</option>
      <option value="pending" ${param.sort eq 'pending' ? 'selected' : ''}>미답변 우선</option>
      <option value="answered" ${param.sort eq 'answered' ? 'selected' : ''}>답변일순</option>
    </select>
  </form>

  <div class="ail-table" role="table" aria-label="관리자 문의 목록">
    <div class="ail-row ail-row-head" role="row">
      <div class="ail-col ail-col-num" role="columnheader">NO.</div>
      <div class="ail-col ail-col-user" role="columnheader">작성자</div>
      <div class="ail-col ail-col-title" role="columnheader">문의 제목</div>
      <div class="ail-col ail-col-status" role="columnheader">상태</div>
      <div class="ail-col ail-col-date" role="columnheader">작성일</div>
      <div class="ail-col ail-col-date" role="columnheader">답변일</div>
      <div class="ail-col ail-col-action" role="columnheader">관리</div>
    </div>

    <c:choose>
      <c:when test="${empty inquiries}">
        <div class="ail-empty">
          <div class="ail-empty-icon">💬</div>
          <div class="ail-empty-msg">등록된 문의가 없습니다.</div>
          <a class="ail-empty-btn" href="${ctx}/admin/dashboard.do">관리자 대시보드로 이동</a>
        </div>
      </c:when>

      <c:otherwise>
        <c:forEach var="inquiry" items="${inquiries}">
          <c:set var="isCompleted" value="${inquiry.status == 2 or inquiry.status eq '2'}" />
          <c:set var="isDeleted"   value="${inquiry.status == 3 or inquiry.status eq '3'}" />

          <div class="ail-row ${isCompleted ? 'completed-row' : ''} ${isDeleted ? 'deleted-row' : ''}" role="row">
            <div class="ail-col ail-col-num" role="cell">
              <span class="ail-num"><c:out value="${inquiry.inquiry_num}" /></span>
            </div>

            <div class="ail-col ail-col-user" role="cell">
              <div class="ail-user">
                <div class="ail-user-avatar">#</div>
                <div>
                  <div class="ail-user-name">회원 <c:out value="${inquiry.user_num}" /></div>
                  <div class="ail-user-sub">USER_NUM</div>
                </div>
              </div>
            </div>

            <div class="ail-col ail-col-title" role="cell">
              <a class="ail-title-link" href="${ctx}/admin/inquiryDetail.do?inquiry_num=${inquiry.inquiry_num}">
                <c:out value="${inquiry.title}" />
              </a>
              <c:if test="${not isCompleted and not isDeleted}">
                <span class="ail-new-tag">REPLY NEEDED</span>
              </c:if>
            </div>

            <div class="ail-col ail-col-status" role="cell">
              <c:choose>
                <c:when test="${isDeleted}">
                  <span class="ail-status-chip deleted">삭제됨</span>
                </c:when>
                <c:when test="${isCompleted}">
                  <span class="ail-status-chip completed">답변완료</span>
                </c:when>
                <c:otherwise>
                  <span class="ail-status-chip pending">답변대기</span>
                </c:otherwise>
              </c:choose>
            </div>

            <div class="ail-col ail-col-date" role="cell">
              <c:out value="${inquiry.created_at}" />
            </div>

            <div class="ail-col ail-col-date" role="cell">
              <c:choose>
                <c:when test="${not empty inquiry.answered_at}">
                  <c:out value="${inquiry.answered_at}" />
                </c:when>
                <c:otherwise>
                  <span class="ail-date-empty">-</span>
                </c:otherwise>
              </c:choose>
            </div>

            <div class="ail-col ail-col-action" role="cell">
              <a class="ail-action-btn view" href="${ctx}/admin/inquiryDetail.do?inquiry_num=${inquiry.inquiry_num}">상세</a>
              <c:choose>
                <c:when test="${isDeleted}">
                  <span class="ail-action-btn disabled">답변불가</span>
                </c:when>
                <c:when test="${isCompleted}">
                  <a class="ail-action-btn edit" href="${ctx}/admin/inquiryAnswerForm.do?inquiry_num=${inquiry.inquiry_num}">수정</a>
                </c:when>
                <c:otherwise>
                  <a class="ail-action-btn answer" href="${ctx}/admin/inquiryAnswerForm.do?inquiry_num=${inquiry.inquiry_num}">답변</a>
                </c:otherwise>
              </c:choose>
            </div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>

  <c:choose>
    <c:when test="${not empty pagingHtml}">
      <div class="ail-pagination">${pagingHtml}</div>
    </c:when>
    <c:otherwise>
      <div class="ail-pagination">
        <a class="ail-page-btn" href="#" aria-label="이전">‹</a>
        <a class="ail-page-num active" href="#">1</a>
        <a class="ail-page-num" href="#">2</a>
        <a class="ail-page-num" href="#">3</a>
        <a class="ail-page-btn" href="#" aria-label="다음">›</a>
      </div>
    </c:otherwise>
  </c:choose>
</section>

<section class="ail-guide-grid">
  <div class="ail-guide-card">
    <div class="ail-guide-title">처리 상태 기준</div>
    <ul class="ail-guide-list">
      <li><strong>답변대기</strong> : 사용자가 문의를 등록했고 아직 답변이 없는 상태</li>
      <li><strong>답변완료</strong> : 관리자가 답변을 등록한 상태</li>
      <li><strong>삭제됨</strong> : 사용자가 문의를 삭제했거나 비공개 처리된 상태</li>
    </ul>
  </div>

  <div class="ail-guide-card lime">
    <div class="ail-guide-title">운영 팁</div>
    <p class="ail-guide-text">
      문의 답변 시 사용자 화면에 그대로 노출되므로 기술적 오류 메시지 대신 이해하기 쉬운 안내 문장으로 작성하세요.
    </p>
  </div>
</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
