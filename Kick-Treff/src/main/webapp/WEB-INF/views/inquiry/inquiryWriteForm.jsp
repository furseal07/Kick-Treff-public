<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  ════════════════════════════════════════════════════════════════
   USR-CS-INQUIRY-WRITE · inquiry/inquiryWriteForm.jsp
   내 1:1 문의 작성 (일반 사용자용)

   URL 예시:
     /com/inquiry/inquiryWriteForm.do

   form submit:
     POST /com/inquiry/inquiryWrite.do
     params: title, content

   ⚠ InquiryWriteAction 완료 후 리다이렉트:
     현재 /com/inquiry/inquiryList.do → /cs/myInquiryList.do 로 수정 권장
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="1:1 문의 작성" />
<c:set var="activeNav"  value="cs" />
<c:set var="pageCss"    value="my-inquiry-write.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="iw-page">

  <%-- ── HERO ──────────────────────────────────────────────── --%>
  <div class="iw-hero">
    <div class="iw-hero-left">
      <div class="iw-eyebrow">USR · CS · INQUIRY WRITE</div>
      <h1 class="iw-title">NEW <span>INQUIRY</span></h1>
      <p class="iw-desc">
        궁금하신 점이나 불편 사항을 남겨주세요.<br>
        확인 후 빠른 시일 내에 답변 드리겠습니다.
      </p>
    </div>
    <div class="iw-hero-right">
      <p class="iw-hero-tip">
        <strong>제목</strong> 최대 100자<br>
        <strong>내용</strong> 최대 3,000자<br>
        <strong>답변</strong> 영업일 1~3일 이내
      </p>
    </div>
  </div>

  <%-- ── 안내 사항 ──────────────────────────────────────────── --%>
  <div class="iw-notice">
    <div class="iw-notice-title">⚠ 문의 전 확인해주세요</div>
    <ul class="iw-notice-list">
      <li>답변 완료 전 문의는 목록에서 삭제할 수 있습니다.</li>
      <li>답변 완료 후에는 수정 및 삭제가 불가합니다.</li>
      <li>동일한 내용의 중복 문의는 답변이 지연될 수 있습니다.</li>
    </ul>
  </div>

  <%-- ── 폼 ─────────────────────────────────────────────────── --%>
  <form id="inquiryWriteForm"
        action="${ctx}/com/inquiry/inquiryWrite.do"
        method="post"
        novalidate>

    <div class="iw-panel">
      <div class="iw-panel-head">
        <span class="iw-panel-title">문의 내용 입력</span>
      </div>
      <div class="iw-panel-body">
      
    <div class="iw-field">
	  <label class="iw-label" for="inquiry_type">
	    문의 유형 <span class="iw-req">*</span>
	  </label>
	
	  <select class="iw-input" id="inquiry_type" name="inquiry_type">
	    <option value="1">계정 관련</option>
	    <option value="2">경기 관련</option>
	    <option value="3">버그 신고</option>
	    <option value="4">기타</option>
	  </select>
	</div>

        <%-- 제목 --%>
        <div class="iw-field">
          <label class="iw-label" for="title">
            제목 <span class="iw-req">*</span>
          </label>
          <input class="iw-input"
                 type="text"
                 id="title"
                 name="title"
                 maxlength="100"
                 placeholder="문의 제목을 입력하세요"
                 autocomplete="off">
          <div class="iw-field-footer">
            <span class="iw-error" id="titleError"></span>
            <span class="iw-counter" id="titleCounter">0 / 100</span>
          </div>
        </div>

        <%-- 문의 내용 --%>
        <div class="iw-field">
          <label class="iw-label" for="content">
            문의 내용 <span class="iw-req">*</span>
          </label>
          <textarea class="iw-textarea"
                    id="content"
                    name="content"
                    maxlength="3000"
                    rows="10"
                    placeholder="문의하실 내용을 자세히 입력해주세요.&#10;&#10;예) 발생한 상황, 오류 메시지, 재현 방법 등을 포함하면 빠른 처리에 도움이 됩니다."></textarea>
          <div class="iw-field-footer">
            <span class="iw-error" id="contentError"></span>
            <span class="iw-counter" id="contentCounter">0 / 3,000</span>
          </div>
        </div>

      </div><%-- panel-body end --%>

      <%-- ── 액션 버튼 ──────────────────────────────────────── --%>
      <div class="iw-actions">
        <a class="iw-btn iw-btn-cancel" href="${ctx}/com/inquiry/inquiryList.do">취소</a>
        <button class="iw-btn iw-btn-submit"
                type="submit"
                id="submitBtn">
          등록 <span class="arrow">→</span>
        </button>
      </div>

    </div><%-- panel end --%>

  </form>

</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>

<script src="${ctx}/js/jquery-3.7.1.min.js"></script>
<script>
(function () {
  var TITLE_MAX   = 100;
  var CONTENT_MAX = 3000;
  var WARN_RATIO  = 0.85; /* 85% 이상이면 카운터 노란색 */

  /* ── 글자 수 카운터 ──────────────────────────────── */
  function updateCounter(inputId, counterId, max) {
    var len = $('#' + inputId).val().length;
    var el  = $('#' + counterId);
    var ratio = len / max;

    el.text(len.toLocaleString() + ' / ' + max.toLocaleString());
    el.removeClass('warn over');
    if (ratio >= 1)         el.addClass('over');
    else if (ratio >= WARN_RATIO) el.addClass('warn');
  }

  $('#title').on('input', function () {
    updateCounter('title', 'titleCounter', TITLE_MAX);
    if ($(this).val().trim().length > 0) {
      $(this).removeClass('error');
      $('#titleError').text('');
    }
  });

  $('#content').on('input', function () {
    updateCounter('content', 'contentCounter', CONTENT_MAX);
    if ($(this).val().trim().length > 0) {
      $(this).removeClass('error');
      $('#contentError').text('');
    }
  });

  /* ── 폼 유효성 검사 ──────────────────────────────── */
  $('#inquiryWriteForm').on('submit', function (e) {
    var valid = true;

    var titleVal   = $.trim($('#title').val());
    var contentVal = $.trim($('#content').val());

    /* 제목 검사 */
    if (titleVal.length === 0) {
      $('#title').addClass('error').focus();
      $('#titleError').text('제목을 입력해주세요.');
      valid = false;
    } else if (titleVal.length > TITLE_MAX) {
      $('#title').addClass('error').focus();
      $('#titleError').text('제목은 ' + TITLE_MAX + '자 이내로 입력해주세요.');
      valid = false;
    }

    /* 내용 검사 */
    if (contentVal.length === 0) {
      $('#content').addClass('error');
      $('#contentError').text('문의 내용을 입력해주세요.');
      if (valid) { $('#content').focus(); }
      valid = false;
    } else if (contentVal.length > CONTENT_MAX) {
      $('#content').addClass('error');
      $('#contentError').text('내용은 ' + CONTENT_MAX.toLocaleString() + '자 이내로 입력해주세요.');
      if (valid) { $('#content').focus(); }
      valid = false;
    }

    if (!valid) {
      e.preventDefault();
      return;
    }

    /* 중복 제출 방지 */
    $('#submitBtn').prop('disabled', true).text('등록 중...');
  });

  /* ── 초기 카운터 표시 ─────────────────────────────── */
  updateCounter('title',   'titleCounter',   TITLE_MAX);
  updateCounter('content', 'contentCounter', CONTENT_MAX);
}());
</script>
