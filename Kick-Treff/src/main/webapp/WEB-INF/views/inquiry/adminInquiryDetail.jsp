<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   ADM-CS-INQUIRY-DETAIL · cs/adminInquiryDetail.jsp
   관리자 문의 상세보기 페이지

   URL 예시:
     /admin/inquiryDetail.do?inquiry_num=1

   기대 request attribute:
     inquiry : InquiryVO

   기존 VO 호환 필드:
     inquiry.inquiry_num
     inquiry.user_num
     inquiry.title
     inquiry.content
     inquiry.answer
     inquiry.status       : 1=답변대기, 2=답변완료, 3=삭제/숨김
     inquiry.created_at
     inquiry.answered_at
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="관리자 문의 상세" />
<c:set var="activeNav"  value="community" />
<c:set var="useSidebar" value="admin" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="adm-inquiry" />
<c:set var="pageCss"    value="admin-inquiry-detail.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="isCompleted" value="${not empty inquiry and (inquiry.status == 2 or inquiry.status eq '2')}" />
<c:set var="isDeleted"   value="${not empty inquiry and (inquiry.status == 3 or inquiry.status eq '3')}" />
<c:set var="hasAnswer"   value="${not empty inquiry and not empty inquiry.answer}" />

<section class="aid-header">
  <div class="aid-header-left">
    <div class="pg-eyebrow">ADM · CS · INQUIRY DETAIL</div>
    <h1 class="pg-title">INQUIRY <span class="invert">DETAIL</span></h1>
    <p class="pg-desc">
      사용자 1:1 문의 내용을 확인하고 답변 상태를 관리합니다.
      답변 완료 처리 전 문의 내용과 작성자 정보를 다시 확인하세요.
    </p>
  </div>

  <div class="aid-header-actions">
    <a class="aid-btn-ghost" href="${ctx}/admin/inquiryList.do">목록으로</a>
    <c:if test="${not empty inquiry and not isDeleted}">
      <a class="aid-btn-primary" href="${ctx}/admin/inquiryAnswerForm.do?inquiry_num=${inquiry.inquiry_num}">
        <c:choose>
          <c:when test="${hasAnswer}">답변 수정</c:when>
          <c:otherwise>답변 작성</c:otherwise>
        </c:choose>
      </a>
    </c:if>
  </div>
</section>

<c:choose>
  <c:when test="${empty inquiry}">
    <section class="aid-empty-panel">
      <div class="aid-empty-icon">?</div>
      <div class="aid-empty-title">문의 정보를 찾을 수 없습니다.</div>
      <p class="aid-empty-desc">
        삭제되었거나 존재하지 않는 문의입니다. 문의 목록에서 다시 선택해주세요.
      </p>
      <a class="aid-empty-btn" href="${ctx}/admin/inquiryList.do">문의 목록으로 이동</a>
    </section>
  </c:when>

  <c:otherwise>
    <section class="aid-summary-grid" aria-label="문의 요약">
      <div class="aid-summary-card ${isCompleted ? 'completed' : ''}">
        <div class="aid-summary-label">Status</div>
        <div class="aid-summary-value">
          <c:choose>
            <c:when test="${isDeleted}">삭제됨</c:when>
            <c:when test="${isCompleted}">답변완료</c:when>
            <c:otherwise>답변대기</c:otherwise>
          </c:choose>
        </div>
        <div class="aid-summary-sub">문의 처리 상태</div>
      </div>

      <div class="aid-summary-card">
        <div class="aid-summary-label">Inquiry No.</div>
        <div class="aid-summary-value">#<c:out value="${inquiry.inquiry_num}" /></div>
        <div class="aid-summary-sub">문의 고유 번호</div>
      </div>

      <div class="aid-summary-card">
        <div class="aid-summary-label">User Nickname</div>
      
         <div class="aid-summary-value"> <c:out value="${inquiry.nickname}" /></div>
        <div class="aid-summary-sub">작성자 닉네임</div>
      </div>

      <div class="aid-summary-card ${hasAnswer ? 'completed' : 'danger'}">
        <div class="aid-summary-label">Answer</div>
        <div class="aid-summary-value">
          <c:choose>
            <c:when test="${hasAnswer}">등록됨</c:when>
            <c:otherwise>미등록</c:otherwise>
          </c:choose>
        </div>
        <div class="aid-summary-sub">관리자 답변 여부</div>
      </div>
    </section>

    <section class="aid-layout">

      <div class="aid-main-col">
        <article class="aid-panel aid-question-panel">
          <div class="aid-panel-head">
            <div>
              <div class="aid-panel-title">Inquiry Content</div>
              <div class="aid-panel-desc">사용자가 접수한 원문 문의입니다.</div>
            </div>
            <c:choose>
              <c:when test="${isDeleted}">
                <span class="aid-status-chip deleted">삭제됨</span>
              </c:when>
              <c:when test="${isCompleted}">
                <span class="aid-status-chip completed">답변완료</span>
              </c:when>
              <c:otherwise>
                <span class="aid-status-chip pending">답변대기</span>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="aid-question-meta">
            <div class="aid-meta-item">
              <span class="aid-meta-label">문의번호</span>
              <span class="aid-meta-value">#<c:out value="${inquiry.inquiry_num}" /></span>
            </div>
            <div class="aid-meta-item">
              <span class="aid-meta-label">작성자</span>
              <span class="aid-meta-value">회원 #<c:out value="${inquiry.user_num}" /></span>
            </div>
            <div class="aid-meta-item">
              <span class="aid-meta-label">접수일</span>
              <span class="aid-meta-value">
                <fmt:formatDate value="${inquiry.created_at}" pattern="yyyy.MM.dd" />
              </span>
            </div>
            <div class="aid-meta-item">
              <span class="aid-meta-label">답변일</span>
              <span class="aid-meta-value">
                <c:choose>
                  <c:when test="${not empty inquiry.answered_at}">
                    <fmt:formatDate value="${inquiry.answered_at}" pattern="yyyy.MM.dd" />
                  </c:when>
                  <c:otherwise>-</c:otherwise>
                </c:choose>
              </span>
            </div>
          </div>

          <div class="aid-question-title-wrap">
            <div class="aid-question-kicker">QUESTION TITLE</div>
            <h2 class="aid-question-title"><c:out value="${inquiry.title}" /></h2>
          </div>

          <div class="aid-content-box">
            <div class="aid-content-label">문의 내용</div>
            <div class="aid-content-text"><c:out value="${inquiry.content}" /></div>
          </div>
        </article>

        <article class="aid-panel aid-answer-panel">
          <div class="aid-panel-head">
            <div>
              <div class="aid-panel-title">Admin Answer</div>
              <div class="aid-panel-desc">현재 등록된 관리자 답변입니다.</div>
            </div>
            <c:if test="${not isDeleted}">
              <a class="aid-panel-link" href="${ctx}/admin/inquiryAnswerForm.do?inquiry_num=${inquiry.inquiry_num}">
                <c:choose>
                  <c:when test="${hasAnswer}">답변 수정 →</c:when>
                  <c:otherwise>답변 작성 →</c:otherwise>
                </c:choose>
              </a>
            </c:if>
          </div>

          <c:choose>
            <c:when test="${hasAnswer}">
              <div class="aid-answer-box">
                <div class="aid-answer-top">
                  <span class="aid-answer-label">운영자 답변</span>
                  <c:if test="${not empty inquiry.answered_at}">
                    <span class="aid-answer-date">
                      <fmt:formatDate value="${inquiry.answered_at}" pattern="yyyy.MM.dd" />
                    </span>
                  </c:if>
                </div>
                <div class="aid-answer-text"><c:out value="${inquiry.answer}" /></div>
              </div>
            </c:when>

            <c:otherwise>
              <div class="aid-no-answer">
                <div class="aid-no-answer-icon">!</div>
                <div class="aid-no-answer-title">아직 답변이 등록되지 않았습니다.</div>
                <p class="aid-no-answer-desc">
                  문의 내용을 확인한 뒤 답변 작성 화면에서 관리자 답변을 등록하세요.
                  답변 등록 시 상태는 답변완료로 변경됩니다.
                </p>
                <c:if test="${not isDeleted}">
                  <a class="aid-no-answer-btn" href="${ctx}/admin/inquiryAnswerForm.do?inquiry_num=${inquiry.inquiry_num}">
                    답변 작성하기
                  </a>
                </c:if>
              </div>
            </c:otherwise>
          </c:choose>
        </article>
      </div>

      <aside class="aid-side-col">
        <section class="aid-side-panel">
          <div class="aid-side-title">처리 정보</div>
          <div class="aid-info-list">
            <div class="aid-info-row">
              <span>문의 상태</span>
              <strong>
                <c:choose>
                  <c:when test="${isDeleted}">삭제됨</c:when>
                  <c:when test="${isCompleted}">답변완료</c:when>
                  <c:otherwise>답변대기</c:otherwise>
                </c:choose>
              </strong>
            </div>
            <div class="aid-info-row">
              <span>작성자 번호</span>
              <strong>#<c:out value="${inquiry.user_num}" /></strong>
            </div>
            <div class="aid-info-row">
              <span>접수일</span>
              <strong><fmt:formatDate value="${inquiry.created_at}" pattern="yyyy.MM.dd" /></strong>
            </div>
            <div class="aid-info-row">
              <span>답변 등록</span>
              <strong>
                <c:choose>
                  <c:when test="${hasAnswer}">완료</c:when>
                  <c:otherwise>대기</c:otherwise>
                </c:choose>
              </strong>
            </div>
          </div>
        </section>

        <section class="aid-side-panel">
          <div class="aid-side-title">빠른 이동</div>
          <div class="aid-quick-list">
            <a class="aid-quick-item" href="${ctx}/admin/inquiryList.do">
              <span>문의 목록</span><b>→</b>
            </a>
            <a class="aid-quick-item" href="${ctx}/admin/inquiryList.do?status=1">
              <span>미답변 문의</span><b>→</b>
            </a>
            <c:if test="${not isDeleted}">
              <a class="aid-quick-item lime" href="${ctx}/admin/inquiryAnswerForm.do?inquiry_num=${inquiry.inquiry_num}">
                <span>
                  <c:choose>
                    <c:when test="${hasAnswer}">답변 수정</c:when>
                    <c:otherwise>답변 작성</c:otherwise>
                  </c:choose>
                </span><b>→</b>
              </a>
            </c:if>
            <a class="aid-quick-item" href="${ctx}/admin/dashboard.do">
              <span>관리자 홈</span><b>→</b>
            </a>
          </div>
        </section>

        <section class="aid-side-panel aid-guide-panel">
          <div class="aid-side-title">답변 가이드</div>
          <ul class="aid-guide-list">
            <li>개인정보, 비밀번호 등 민감 정보는 답변에 직접 노출하지 마세요.</li>
            <li>처리 불가 건은 사유와 다음 안내 경로를 함께 작성하세요.</li>
            <li>답변 완료 후 사용자는 내 문의 내역에서 답변을 확인할 수 있습니다.</li>
          </ul>
        </section>
      </aside>
    </section>
  </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
