<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  ════════════════════════════════════════════════════════════════
   USR-CS-INQUIRY-DETAIL · inquiry/myInquiryDetail.jsp
   내 1:1 문의 상세 (일반 사용자용)

   URL 예시:
     /cs/myInquiryDetail.do?inquiry_num=1

   request attribute:
     inquiry : InquiryVO
       - inquiry_num
       - title
       - content
       - answer       (null or empty = 미답변)
       - status       1=답변대기  2=답변완료
       - created_at
       - answer_at

   ⚠ MyInquiryDetailAction return path 확인:
     "/WEB-INF/views/inquiry/myInquiryDetail.jsp" 으로 통일
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="내 문의 상세" />
<c:set var="activeNav"  value="community" />
<c:set var="hasSidebar" value="true" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="cs-my" />
<c:set var="pageCss"    value="my-inquiry-detail.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<%-- 상태 플래그 --%>
<c:set var="isCompleted" value="${not empty inquiry and (inquiry.status == 2 or inquiry.status eq '2')}" />
<c:set var="hasAnswer"   value="${not empty inquiry and not empty inquiry.answer}" />

<section class="mid-page">

  <%-- ── HERO ──────────────────────────────────────────────── --%>
  <div class="mid-hero">
    <div class="mid-hero-left">
      <div class="mid-eyebrow">USR · CS · INQUIRY DETAIL</div>
      <h1 class="mid-title">MY <span>INQUIRY</span></h1>
      <p class="mid-desc">
        문의 내용과 관리자 답변을 확인할 수 있습니다.<br>
        답변 완료 전까지는 문의를 삭제할 수 있습니다.
      </p>
    </div>
    <div class="mid-hero-right">
      <c:if test="${not empty inquiry}">
        <div class="mid-hero-num"># <c:out value="${inquiry.inquiry_num}" /></div>
        <span class="mid-status-badge ${isCompleted ? 'completed' : 'pending'}">
          <c:choose>
            <c:when test="${isCompleted}">답변완료</c:when>
            <c:otherwise>답변대기</c:otherwise>
          </c:choose>
        </span>
      </c:if>
    </div>
  </div>

  <%-- ── 존재하지 않는 문의 ─────────────────────────────────── --%>
  <c:if test="${empty inquiry}">
    <div class="mid-empty-panel">
      <div class="mid-empty-icon">?</div>
      <div class="mid-empty-title">문의를 찾을 수 없습니다.</div>
      <p class="mid-empty-desc">
        삭제되었거나 존재하지 않는 문의입니다.<br>
        문의 목록에서 다시 확인해주세요.
      </p>
      <a class="mid-empty-btn" href="${ctx}/cs/myInquiryList.do">← 목록으로 이동</a>
    </div>
  </c:if>

  <c:if test="${not empty inquiry}">

    <%-- ── 요약 카드 ──────────────────────────────────────────── --%>
    <div class="mid-summary-grid">
      <div class="mid-summary-card ${isCompleted ? 'green-accent' : 'amber-accent'}">
        <div class="mid-summary-label">Status</div>
        <div class="mid-summary-value ${isCompleted ? 'green' : 'amber'}">
          <c:choose>
            <c:when test="${isCompleted}">DONE</c:when>
            <c:otherwise>WAIT</c:otherwise>
          </c:choose>
        </div>
        <div class="mid-summary-sub">
          <c:choose>
            <c:when test="${isCompleted}">답변 완료</c:when>
            <c:otherwise>답변 대기중</c:otherwise>
          </c:choose>
        </div>
      </div>

      <div class="mid-summary-card accent">
        <div class="mid-summary-label">Inquiry No.</div>
        <div class="mid-summary-value"># <c:out value="${inquiry.inquiry_num}" /></div>
        <div class="mid-summary-sub">문의 고유 번호</div>
      </div>

      <div class="mid-summary-card">
        <div class="mid-summary-label">Date</div>
        <div class="mid-summary-value" style="font-size:16px; padding-top:4px;">
          <fmt:formatDate value="${inquiry.created_at}" pattern="yyyy.MM.dd" />
        </div>
        <div class="mid-summary-sub">문의 작성일</div>
      </div>
    </div>

    <%-- ── 문의 내용 ───────────────────────────────────────────── --%>
    <div class="mid-section">
      <div class="mid-section-header">
        <span class="mid-section-label">문의 내용</span>
        <div class="mid-section-line"></div>
      </div>
      <div class="mid-content-box">
        <div class="mid-inquiry-title">
          <c:out value="${inquiry.title}" />
        </div>
        <div class="mid-meta-row">
          <span class="mid-meta-item">
            <span class="mid-meta-label">작성일</span>
            <fmt:formatDate value="${inquiry.created_at}" pattern="yyyy년 MM월 dd일" />
          </span>
          <div class="mid-meta-divider"></div>
          <span class="mid-meta-item">
            <span class="mid-meta-label">상태</span>
            <c:choose>
              <c:when test="${isCompleted}">답변 완료</c:when>
              <c:otherwise>답변 대기</c:otherwise>
            </c:choose>
          </span>
        </div>
        <div class="mid-content-body">
          <c:out value="${inquiry.content}" />
        </div>
      </div>
    </div>

    <%-- ── 관리자 답변 ─────────────────────────────────────────── --%>
    <div class="mid-section mid-answer-section ${isCompleted ? '' : 'pending'}">
      <div class="mid-section-header">
        <span class="mid-section-label">관리자 답변</span>
        <div class="mid-section-line"></div>
      </div>
      <div class="mid-answer-box">
        <c:choose>
          <c:when test="${hasAnswer}">
            <div class="mid-answer-meta">
              <span class="mid-answer-from">KICK-TREFF 운영팀</span>
              <c:if test="${not empty inquiry.answer_at}">
                <span class="mid-answer-date">
                  <fmt:formatDate value="${inquiry.answer_at}" pattern="yyyy.MM.dd" />
                </span>
              </c:if>
            </div>
            <div class="mid-answer-body">
              <c:out value="${inquiry.answer}" />
            </div>
          </c:when>
          <c:otherwise>
            <div class="mid-pending-block">
              <div class="mid-pending-icon">⏳</div>
              <div class="mid-pending-title">답변 대기중</div>
              <p class="mid-pending-desc">
                아직 관리자 답변이 등록되지 않았습니다.<br>
                빠른 시일 내에 답변 드리겠습니다.
              </p>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

    <%-- ── 액션 버튼 ───────────────────────────────────────────── --%>
    <div class="mid-actions">
      <a class="mid-btn-back" href="${ctx}/cs/myInquiryList.do">목록으로</a>

      <%-- 답변 완료 전에만 삭제 가능 --%>
      <c:if test="${not isCompleted}">
        <button class="mid-btn-delete" type="button"
                onclick="confirmDelete(${inquiry.inquiry_num})">
          삭제
        </button>
      </c:if>
    </div>

  </c:if><%-- end c:if inquiry --%>

</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>

<script>
  function confirmDelete(inquiryNum) {
    if (confirm('문의를 삭제하시겠습니까?\n삭제된 문의는 복구할 수 없습니다.')) {
      location.href = '${ctx}/cs/myInquiryDelete.do?inquiry_num=' + inquiryNum;
    }
  }
</script>
