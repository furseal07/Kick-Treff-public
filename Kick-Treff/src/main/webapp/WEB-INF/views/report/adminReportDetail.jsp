<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle"  value="관리자 신고 상세" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-reports" />
<c:set var="pageCss"    value="admin-report.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="isPending"   value="${report.status == 1}" />
<c:set var="isCompleted" value="${report.status == 2}" />
<c:set var="isRejected"  value="${report.status == 3}" />

<section class="ar-hero ar-hero--detail">
  <div>
    <div class="ar-eyebrow">ADM · REPORT DETAIL</div>
    <h1 class="ar-title">REPORT #<c:out value="${report.report_num}" /></h1>
    <p class="ar-desc">
      신고 내용, 신고자, 대상자를 확인하고 처리 결과를 저장합니다.
      처리 완료 선택 시 선택적으로 대상 회원을 정지 처리할 수 있습니다.
    </p>
  </div>

  <div class="ar-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/report/list.do">목록으로</a>
    <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/report/list.do?status=1">대기 목록</a>
  </div>
</section>

<section class="ar-detail-grid">
  <article class="ar-detail-card ${isPending ? 'danger' : ''}">
    <span class="ar-detail-label">처리 상태</span>
    <strong class="ar-detail-value">
      <c:out value="${report.statusLabel}" />
    </strong>
    <span class="ar-detail-sub">REPORT.status</span>
  </article>

  <article class="ar-detail-card">
    <span class="ar-detail-label">신고 유형</span>
    <strong class="ar-detail-value">
      <c:out value="${report.reportTypeLabel}" />
    </strong>
    <span class="ar-detail-sub">REPORT.report_type</span>
  </article>

  <article class="ar-detail-card">
    <span class="ar-detail-label">신고자</span>
    <strong class="ar-detail-value">
      <c:out value="${report.reporterNickname}" />
    </strong>
    <span class="ar-detail-sub">@<c:out value="${report.reporterLoginId}" /></span>
  </article>

  <article class="ar-detail-card ${report.targetStatus == 2 ? 'warning' : ''}">
    <span class="ar-detail-label">대상자 상태</span>
    <strong class="ar-detail-value">
      <c:out value="${report.targetStatusLabel}" />
    </strong>
    <span class="ar-detail-sub"><c:out value="${report.targetNickname}" /></span>
  </article>
</section>

<section class="ar-detail-layout">
  <div class="ar-detail-main">
    <article class="ar-panel">
      <div class="ar-panel-head">
        <div>
          <div class="ar-panel-kicker">REPORT CONTENT</div>
          <h2 class="ar-panel-title">신고 내용</h2>
        </div>

        <c:choose>
          <c:when test="${isPending}">
            <span class="ar-status pending">처리대기</span>
          </c:when>
          <c:when test="${isCompleted}">
            <span class="ar-status completed">처리완료</span>
          </c:when>
          <c:when test="${isRejected}">
            <span class="ar-status rejected">반려</span>
          </c:when>
        </c:choose>
      </div>

      <div class="ar-info-table">
        <div class="ar-info-row">
          <span>신고 번호</span>
          <strong>#<c:out value="${report.report_num}" /></strong>
        </div>
        <div class="ar-info-row">
          <span>접수일</span>
          <strong><fmt:formatDate value="${report.created_at}" pattern="yyyy.MM.dd" /></strong>
        </div>
        <div class="ar-info-row">
          <span>처리일</span>
          <strong>
            <c:choose>
              <c:when test="${not empty report.processed_at}">
                <fmt:formatDate value="${report.processed_at}" pattern="yyyy.MM.dd" />
              </c:when>
              <c:otherwise>-</c:otherwise>
            </c:choose>
          </strong>
        </div>
        <div class="ar-info-row">
          <span>대상 ID</span>
          <strong><c:out value="${report.target_id}" /></strong>
        </div>
      </div>

      <div class="ar-content-box">
        <div class="ar-content-label">신고 사유</div>
        <p class="ar-content-text"><c:out value="${report.reason}" /></p>
      </div>

      <c:if test="${not empty report.response}">
        <div class="ar-content-box ar-content-box--response">
          <div class="ar-content-label">기존 처리 메모</div>
          <p class="ar-content-text"><c:out value="${report.response}" /></p>
        </div>
      </c:if>
    </article>

    <article class="ar-panel">
      <div class="ar-panel-head">
        <div>
          <div class="ar-panel-kicker">PROCESS REPORT</div>
          <h2 class="ar-panel-title">신고 처리</h2>
        </div>
      </div>

      <form class="ar-process-form" method="post" action="${ctx}/adm/report/process.do">
        <input type="hidden" name="report_num" value="${report.report_num}">

        <div class="form-group">
          <label class="bs-label">처리 결과 <span class="req">*</span></label>
          <div class="ar-radio-row">
            <label class="ar-radio">
              <input type="radio" name="processStatus" value="2" <c:if test="${isCompleted}">checked</c:if>>
              <span>처리 완료</span>
            </label>
            <label class="ar-radio">
              <input type="radio" name="processStatus" value="3" <c:if test="${isRejected}">checked</c:if>>
              <span>신고 반려</span>
            </label>
          </div>
          <div class="form-hint">처리 완료는 신고가 유효하다고 판단한 경우, 반려는 증거 부족·오신고인 경우 사용합니다.</div>
        </div>

        <div class="form-group">
          <label class="bs-label" for="sanctionDays">대상 회원 제재</label>
          <select class="bs-select" id="sanctionDays" name="sanctionDays">
            <option value="0">제재 없음</option>
            <option value="7">7일 정지</option>
            <option value="30">30일 정지</option>
            <option value="9999">영구 정지</option>
          </select>
          <div class="form-hint">반려 처리 시 제재는 자동으로 적용되지 않습니다. 관리자 계정은 제재 대상에서 제외됩니다.</div>
        </div>

        <div class="form-group">
          <label class="bs-label" for="response">처리 메모 <span class="req">*</span></label>
          <textarea class="bs-textarea ar-process-textarea" id="response" name="response"
                    placeholder="처리 결과와 사유를 입력하세요."><c:out value="${report.response}" /></textarea>
        </div>

        <div class="ar-process-actions">
          <button class="bs-btn bs-btn-primary bs-btn-md" type="submit"
                  onclick="return confirm('신고 처리 결과를 저장하시겠습니까?');">
            처리 저장
          </button>
          <a class="bs-btn bs-btn-ghost bs-btn-md" href="${ctx}/adm/report/list.do">취소</a>
        </div>
      </form>
    </article>
  </div>

  <aside class="ar-detail-side">
    <article class="ar-panel">
      <div class="ar-panel-head">
        <div>
          <div class="ar-panel-kicker">REPORTER</div>
          <h2 class="ar-panel-title">신고자</h2>
        </div>
      </div>

      <div class="ar-user-card">
        <div class="ar-user-avatar">R</div>
        <div>
          <div class="ar-user-card-name"><c:out value="${report.reporterNickname}" /></div>
          <div class="ar-user-card-id">@<c:out value="${report.reporterLoginId}" /></div>
          <div class="ar-user-card-meta">회원번호 #<c:out value="${report.user_num}" /></div>
        </div>
      </div>
    </article>

    <article class="ar-panel">
      <div class="ar-panel-head">
        <div>
          <div class="ar-panel-kicker">TARGET</div>
          <h2 class="ar-panel-title">신고 대상</h2>
        </div>
      </div>

      <div class="ar-user-card">
        <div class="ar-user-avatar ar-user-avatar--target">T</div>
        <div>
          <div class="ar-user-card-name"><c:out value="${report.targetNickname}" /></div>
          <div class="ar-user-card-id">@<c:out value="${report.targetLoginId}" /></div>
          <div class="ar-user-card-meta">
            회원번호 #<c:out value="${report.target_id}" /> ·
            <c:out value="${report.targetStatusLabel}" />
          </div>
        </div>
      </div>
    </article>
  </aside>
</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>