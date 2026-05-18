<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle"  value="관리자 신고 관리" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-reports" />
<c:set var="pageCss"    value="admin-report.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="ar-hero">
  <div>
    <div class="ar-eyebrow">ADM · CS · REPORT</div>
    <h1 class="ar-title">REPORT MANAGEMENT</h1>
    <p class="ar-desc">
      회원 신고를 확인하고 처리 결과를 기록합니다.
      필요한 경우 신고 대상 회원을 정지 상태로 전환할 수 있습니다.
    </p>
  </div>

  <div class="ar-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/dashboard.do">대시보드</a>
    <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/report/list.do?status=1">처리대기만 보기</a>
  </div>
</section>

<section class="ar-stat-grid">
  <a class="ar-stat-card danger" href="${ctx}/adm/report/list.do?status=1">
    <span class="ar-stat-label">처리 대기</span>
    <strong class="ar-stat-value"><c:out value="${pendingCount}" /></strong>
    <span class="ar-stat-sub">status = 1</span>
  </a>

  <a class="ar-stat-card success" href="${ctx}/adm/report/list.do?status=2">
    <span class="ar-stat-label">처리 완료</span>
    <strong class="ar-stat-value"><c:out value="${completedCount}" /></strong>
    <span class="ar-stat-sub">status = 2</span>
  </a>

  <a class="ar-stat-card muted" href="${ctx}/adm/report/list.do?status=3">
    <span class="ar-stat-label">반려</span>
    <strong class="ar-stat-value"><c:out value="${rejectedCount}" /></strong>
    <span class="ar-stat-sub">status = 3</span>
  </a>

  <a class="ar-stat-card" href="${ctx}/adm/report/list.do">
    <span class="ar-stat-label">현재 검색 결과</span>
    <strong class="ar-stat-value"><c:out value="${count}" /></strong>
    <span class="ar-stat-sub">filtered rows</span>
  </a>
</section>

<section class="ar-filter-panel">
  <form class="ar-filter-form" action="${ctx}/adm/report/list.do" method="get">
    <div class="ar-filter-row">
      <div class="form-group">
        <label class="bs-label" for="status">처리 상태</label>
        <select class="bs-select" id="status" name="status">
          <option value="">전체</option>
          <option value="1" <c:if test="${status eq '1'}">selected</c:if>>처리대기</option>
          <option value="2" <c:if test="${status eq '2'}">selected</c:if>>처리완료</option>
          <option value="3" <c:if test="${status eq '3'}">selected</c:if>>반려</option>
        </select>
      </div>

      <div class="form-group">
        <label class="bs-label" for="reportType">신고 대상</label>
        <select class="bs-select" id="reportType" name="reportType">
          <option value="">전체</option>
          <option value="1" <c:if test="${reportType eq '1'}">selected</c:if>>게시글</option>
          <option value="2" <c:if test="${reportType eq '2'}">selected</c:if>>댓글</option>
          <option value="3" <c:if test="${reportType eq '3'}">selected</c:if>>회원</option>
        </select>
      </div>

      <div class="form-group">
        <label class="bs-label" for="sort">정렬</label>
        <select class="bs-select" id="sort" name="sort">
          <option value="latest" <c:if test="${sort eq 'latest'}">selected</c:if>>최신순</option>
          <option value="oldest" <c:if test="${sort eq 'oldest'}">selected</c:if>>오래된순</option>
          <option value="processed" <c:if test="${sort eq 'processed'}">selected</c:if>>처리일순</option>
        </select>
      </div>
    </div>

    <div class="ar-filter-row ar-filter-row--search">
      <div class="form-group">
        <label class="bs-label" for="searchType">검색 기준</label>
        <select class="bs-select" id="searchType" name="searchType">
          <option value="all" <c:if test="${searchType eq 'all'}">selected</c:if>>전체</option>
          <option value="reporter" <c:if test="${searchType eq 'reporter'}">selected</c:if>>신고자</option>
          <option value="target" <c:if test="${searchType eq 'target'}">selected</c:if>>대상자</option>
          <option value="reason" <c:if test="${searchType eq 'reason'}">selected</c:if>>신고 사유</option>
        </select>
      </div>

      <div class="form-group ar-filter-keyword">
        <label class="bs-label" for="keyword">검색어</label>
        <input class="bs-input" type="text" id="keyword" name="keyword"
               value="${keyword}" placeholder="닉네임 또는 신고 사유를 입력하세요">
      </div>

      <div class="ar-filter-actions">
        <button class="bs-btn bs-btn-primary bs-btn-md" type="submit">검색</button>
        <a class="bs-btn bs-btn-ghost bs-btn-md" href="${ctx}/adm/report/list.do">초기화</a>
      </div>
    </div>
  </form>
</section>

<section class="ar-table-panel">
  <div class="ar-panel-head">
    <div>
      <div class="ar-panel-kicker">REPORT LIST</div>
      <h2 class="ar-panel-title">신고 목록</h2>
    </div>
    <span class="ar-panel-count">총 <c:out value="${count}" />건</span>
  </div>

  <c:choose>
    <c:when test="${empty list}">
      <div class="ar-empty">
        <div class="ar-empty-icon">⚠️</div>
        <div class="ar-empty-title">신고 데이터가 없습니다.</div>
        <p class="ar-empty-desc">검색 조건을 변경하거나 더미 데이터의 REPORT 테이블을 확인하세요.</p>
      </div>
    </c:when>

    <c:otherwise>
      <div class="ar-table">
        <div class="ar-thead">
          <div>No.</div>
          <div>유형</div>
          <div>신고자</div>
          <div>대상자</div>
          <div>신고 사유</div>
          <div>상태</div>
          <div>접수일</div>
          <div>관리</div>
        </div>

        <c:forEach var="r" items="${list}">
          <div class="ar-row">
            <div class="ar-cell ar-num">#<c:out value="${r.report_num}" /></div>

            <div class="ar-cell">
              <span class="ar-type-chip type-${r.report_type}">
                <c:out value="${r.reportTypeLabel}" />
              </span>
            </div>

            <div class="ar-cell">
              <div class="ar-user-name"><c:out value="${r.reporterNickname}" /></div>
              <div class="ar-user-id">@<c:out value="${r.reporterLoginId}" /></div>
            </div>

            <div class="ar-cell">
              <div class="ar-user-name"><c:out value="${r.targetNickname}" /></div>
              <div class="ar-user-id">@<c:out value="${r.targetLoginId}" /></div>
            </div>

            <div class="ar-cell ar-reason">
              <c:out value="${r.reason}" />
            </div>

            <div class="ar-cell">
              <c:choose>
                <c:when test="${r.status == 1}">
                  <span class="ar-status pending">처리대기</span>
                </c:when>
                <c:when test="${r.status == 2}">
                  <span class="ar-status completed">처리완료</span>
                </c:when>
                <c:when test="${r.status == 3}">
                  <span class="ar-status rejected">반려</span>
                </c:when>
                <c:otherwise>
                  <span class="ar-status muted">미정</span>
                </c:otherwise>
              </c:choose>
            </div>

            <div class="ar-cell ar-date">
              <fmt:formatDate value="${r.created_at}" pattern="yyyy.MM.dd" />
            </div>

            <div class="ar-cell">
              <a class="ar-action" href="${ctx}/adm/report/detail.do?report_num=${r.report_num}">
                상세
              </a>
            </div>
          </div>
        </c:forEach>
      </div>

      <div class="ar-paging">
        ${pagingHtml}
      </div>
    </c:otherwise>
  </c:choose>
</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>