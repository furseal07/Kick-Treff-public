<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="pageTitle" value="신고하기" />
<c:set var="activeNav" value="cs" />
<c:set var="pageCss" value="cs-main.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="cs-page">

  <div class="cs-hero cs-hero-small">
    <div class="cs-eyebrow">KICK-TREFF REPORT</div>
    <h1 class="cs-title">REPORT</h1>
    <p class="cs-desc">
      부적절한 게시글, 댓글, 회원을 신고할 수 있습니다.
      접수된 신고는 관리자가 확인 후 처리합니다.
    </p>
  </div>

  <form class="cs-form-panel"
        action="${ctx}/com/report/write.do"
        method="post"
        onsubmit="return validateReportForm();">

    <input type="hidden" name="targetType" value="${target.targetType}">
    <input type="hidden" name="targetId" value="${target.targetId}">

    <div class="cs-target-box">
      <div class="cs-target-title">
        신고 대상: <c:out value="${target.reportTypeLabel}" />
      </div>
      <div class="cs-target-meta">
        대상 번호: <c:out value="${target.targetRefId}" /><br>
        작성자: <c:out value="${target.targetNickname}" /><br>
        제목:
        <c:choose>
          <c:when test="${not empty target.title}">
            <c:out value="${target.title}" />
          </c:when>
          <c:otherwise>-</c:otherwise>
        </c:choose>
      </div>
    </div>

    <div class="cs-field">
      <label class="cs-label" for="reasonCode">신고 사유 *</label>
      <select class="cs-select" id="reasonCode" name="reasonCode">
        <option value="">신고 사유를 선택하세요</option>

        <c:choose>
          <c:when test="${target.targetType eq 'USER'}">
            <option value="abuse">욕설/비방</option>
            <option value="noshow">노쇼</option>
            <option value="manner">매너 불량</option>
            <option value="false">허위 정보</option>
            <option value="etc">기타</option>
          </c:when>
          <c:otherwise>
            <option value="abuse">욕설/비방</option>
            <option value="spam">스팸/광고</option>
            <option value="adult">음란물</option>
            <option value="false">허위 정보</option>
            <option value="etc">기타</option>
          </c:otherwise>
        </c:choose>
      </select>
    </div>

    <div class="cs-field">
      <label class="cs-label" for="reasonDetail">상세 내용</label>
      <textarea class="cs-textarea"
                id="reasonDetail"
                name="reasonDetail"
                maxlength="500"
                placeholder="신고 사유를 자세히 입력해주세요. 관리자가 확인하는 데 도움이 됩니다."></textarea>
    </div>

    <div class="cs-actions">
      <a class="cs-btn" href="${ctx}${target.returnUrl}">취소</a>
      <button class="cs-btn danger" type="submit">신고 접수</button>
    </div>

  </form>

</section>

<script>
function validateReportForm() {
  var reasonCode = document.getElementById('reasonCode');
  var reasonDetail = document.getElementById('reasonDetail');

  if (!reasonCode.value) {
    alert('신고 사유를 선택해주세요.');
    reasonCode.focus();
    return false;
  }

  if (reasonDetail.value.length > 500) {
    alert('상세 내용은 500자 이내로 입력해주세요.');
    reasonDetail.focus();
    return false;
  }

  return confirm('신고를 접수하시겠습니까?');
}
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>