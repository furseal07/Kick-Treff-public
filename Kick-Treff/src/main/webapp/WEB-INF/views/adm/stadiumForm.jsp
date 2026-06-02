<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="isUpdate" value="${mode eq 'update'}" />
<c:set var="pageTitle"  value="${isUpdate ? '관리자 구장 수정' : '관리자 구장 등록'}" />
<c:set var="activeNav"  value="match" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-stadiums" />
<c:set var="pageCss"    value="admin-stadium.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="as-stadium-form-page ${isUpdate ? 'as-stadium-edit-page' : 'as-stadium-create-page'}">

<section class="as-hero as-hero--form">
  <div>
    <div class="as-eyebrow">ADM · STADIUM FORM</div>
    <h1 class="as-title">
      <c:choose>
        <c:when test="${isUpdate}">EDIT STADIUM</c:when>
        <c:otherwise>CREATE STADIUM</c:otherwise>
      </c:choose>
    </h1>
    <p class="as-desc">
      구장 기본 정보와 담당 심판을 등록합니다.
      현재 DB 구조에서는 구장 1개에 대표 심판 1명을 연결합니다.
    </p>
  </div>

  <div class="as-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/stadium/list.do">구장 목록</a>
    <c:if test="${isUpdate}">
      <a class="bs-btn bs-btn-outline-lime bs-btn-sm"
         href="${ctx}/adm/stadium/detail.do?stadium_num=${stadium.stadiumNum}">
        상세로
      </a>
    </c:if>
  </div>
</section>

<c:if test="${not empty errorMsg}">
  <div class="as-form-alert">
    <strong>입력 오류</strong>
    <span><c:out value="${errorMsg}" /></span>
  </div>
</c:if>

<section class="as-form-layout">
  <form class="as-stadium-form"
        action="${formAction}"
        method="post"
        enctype="multipart/form-data">

    <c:if test="${isUpdate}">
      <input type="hidden" name="stadium_num" value="${stadium.stadiumNum}">
    </c:if>

    <input type="hidden" name="photo" value="${stadium.photo}">

    <article class="as-panel">
      <div class="as-panel-head">
        <div>
          <div class="as-panel-kicker">BASIC INFO</div>
          <h2 class="as-panel-title">구장 기본 정보</h2>
        </div>
      </div>

      <div class="as-form-grid">
        <div class="form-group">
          <label class="bs-label" for="name">구장명 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="name"
                 name="name"
                 value="${stadium.name}"
                 maxlength="100"
                 placeholder="예: 강남 풋살파크">
        </div>

        <div class="form-group">
          <label class="bs-label" for="phone">연락처 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="phone"
                 name="phone"
                 value="${stadium.phone}"
                 maxlength="15"
                 placeholder="예: 02-1111-0001">
          <div class="form-hint">숫자와 하이픈만 입력하세요.</div>
        </div>

        <div class="form-group as-form-wide">
          <label class="bs-label" for="address">주소 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="address"
                 name="address"
                 value="${stadium.address}"
                 maxlength="400"
                 placeholder="예: 서울 강남구 테헤란로 123">
        </div>

        <div class="form-group">
          <label class="bs-label" for="sportType">종목 <span class="req">*</span></label>
          <select class="bs-select" id="sportType" name="sportType">
            <option value="1" <c:if test="${stadium.sportType == 1}">selected</c:if>>축구</option>
            <option value="2" <c:if test="${stadium.sportType == 2}">selected</c:if>>풋살</option>
          </select>
        </div>

        <div class="form-group">
          <label class="bs-label" for="status">운영 상태 <span class="req">*</span></label>
          <select class="bs-select" id="status" name="status">
            <option value="1" <c:if test="${stadium.status == 1}">selected</c:if>>AVAILABLE / 운영</option>
            <option value="2" <c:if test="${stadium.status == 2}">selected</c:if>>SUSPENDED / 점검</option>
          </select>
          <div class="form-hint">폐쇄 처리는 상세 화면의 상태 변경 기능을 사용합니다.</div>
        </div>

        <div class="form-group">
          <label class="bs-label" for="openTime">오픈 시간 <span class="req">*</span></label>
          <input class="bs-input"
                 type="number"
                 id="openTime"
                 name="openTime"
                 value="${stadium.openTime}"
                 min="0"
                 max="24">
        </div>

        <div class="form-group">
          <label class="bs-label" for="closeTime">마감 시간 <span class="req">*</span></label>
          <input class="bs-input"
                 type="number"
                 id="closeTime"
                 name="closeTime"
                 value="${stadium.closeTime}"
                 min="0"
                 max="24">
        </div>

        <div class="form-group">
          <label class="bs-label" for="fee">기본 대관료 <span class="req">*</span></label>
          <input class="bs-input"
                 type="number"
                 id="fee"
                 name="fee"
                 value="${stadium.fee}"
                 min="0"
                 max="9999999"
                 step="1000">
        </div>

        <div class="form-group">
          <label class="bs-label" for="refUserNum">담당 심판 <span class="req">*</span></label>
          <select class="bs-select" id="refUserNum" name="refUserNum">
            <option value="">심판 선택</option>
            <c:forEach var="ref" items="${refereeList}">
              <option value="${ref.userNum}"
                <c:if test="${stadium.refUserNum == ref.userNum}">selected</c:if>>
                <c:out value="${ref.optionLabel}" />
              </option>
            </c:forEach>
          </select>
          <div class="form-hint">ACTIVE 상태의 REF 계정만 표시됩니다.</div>
        </div>

        <div class="form-group as-form-wide">
          <label class="bs-label" for="descri">구장 소개</label>
          <textarea class="bs-textarea as-form-textarea"
                    id="descri"
                    name="descri"
                    maxlength="4000"
                    placeholder="주차, 샤워실, 야간 조명 등 구장 정보를 입력하세요."><c:out value="${stadium.descri}" /></textarea>
        </div>
      </div>
    </article>

    <article class="as-panel">
      <div class="as-panel-head">
        <div>
          <div class="as-panel-kicker">PHOTO</div>
          <h2 class="as-panel-title">구장 이미지</h2>
        </div>
      </div>

      <div class="as-photo-form">
        <div class="as-photo-preview">
		  <c:choose>
		    <c:when test="${not empty stadium.displayPhoto}">
		
		      <c:choose>
		        <%-- 외부 URL --%>
		        <c:when test="${fn:startsWith(stadium.displayPhoto, 'http://') or fn:startsWith(stadium.displayPhoto, 'https://')}">
		          <c:set var="stadiumFormPhotoSrc" value="${stadium.displayPhoto}" />
		        </c:when>
		
		        <%-- /upload/a.png, /uploads/stadium/a.png, /images/default-stadium.jpg --%>
		        <c:when test="${fn:startsWith(stadium.displayPhoto, '/')}">
		          <c:set var="stadiumFormPhotoSrc" value="${ctx}${stadium.displayPhoto}" />
		        </c:when>
		
		        <%-- upload/a.png, uploads/stadium/a.png, images/default-stadium.jpg --%>
		        <c:when test="${fn:startsWith(stadium.displayPhoto, 'upload/') 
		                    or fn:startsWith(stadium.displayPhoto, 'uploads/')
		                    or fn:startsWith(stadium.displayPhoto, 'images/')}">
		          <c:set var="stadiumFormPhotoSrc" value="${ctx}/${stadium.displayPhoto}" />
		        </c:when>
		
		        <%-- 파일명만 있는 경우 --%>
		        <c:otherwise>
		          <c:set var="stadiumFormPhotoSrc" value="${ctx}/upload/${stadium.displayPhoto}" />
		        </c:otherwise>
		      </c:choose>
		
		      <img src="${stadiumFormPhotoSrc}" alt="구장 이미지"
		           onerror="this.style.display='none'; this.parentNode.classList.add('no-img');">
		
		    </c:when>
		
		    <c:otherwise>
		      <span>🏟️</span>
		    </c:otherwise>
		  </c:choose>
		</div>

        <div class="as-photo-fields">
          <div class="form-group">
            <label class="bs-label" for="stadiumPhotoFile">이미지 업로드</label>
            <input class="bs-input"
                   type="file"
                   id="stadiumPhotoFile"
                   name="stadiumPhotoFile"
                   accept=".jpg,.jpeg,.png,image/jpeg,image/png">
            <div class="form-hint">JPG, JPEG, PNG만 가능. 최대 5MB.</div>
          </div>

          <c:if test="${isUpdate}">
            <label class="as-check">
              <input type="checkbox" name="removePhoto" value="Y">
              <span>현재 이미지 삭제 후 기본 이미지로 변경</span>
            </label>
          </c:if>
        </div>
      </div>
    </article>

    <c:if test="${isUpdate}">
      <article class="as-panel">
        <div class="as-panel-head">
          <div>
            <div class="as-panel-kicker">UPDATE REASON</div>
            <h2 class="as-panel-title">수정 사유</h2>
          </div>
        </div>

        <div class="as-form-reason">
          <label class="bs-label" for="reason">수정 사유 <span class="req">*</span></label>
          <textarea class="bs-textarea as-reason"
                    id="reason"
                    name="reason"
                    maxlength="200"
                    placeholder="관리자 수정 사유를 입력하세요. 담당 심판 변경 시 기존/신규 심판에게 알림이 발송됩니다."></textarea>
        </div>
      </article>
    </c:if>

    <div class="as-form-actions">
      <button class="bs-btn bs-btn-primary bs-btn-md" type="submit">
        <c:choose>
          <c:when test="${isUpdate}">수정 저장</c:when>
          <c:otherwise>구장 등록</c:otherwise>
        </c:choose>
      </button>

      <c:choose>
        <c:when test="${isUpdate}">
          <a class="bs-btn bs-btn-ghost bs-btn-md"
             href="${ctx}/adm/stadium/detail.do?stadium_num=${stadium.stadiumNum}">
            취소
          </a>
        </c:when>
        <c:otherwise>
          <a class="bs-btn bs-btn-ghost bs-btn-md" href="${ctx}/adm/stadium/list.do">
            취소
          </a>
        </c:otherwise>
      </c:choose>
    </div>

  </form>

  <aside class="as-form-side">
    <article class="as-panel">
      <div class="as-panel-head">
        <div>
          <div class="as-panel-kicker">REFEREE LIST</div>
          <h2 class="as-panel-title">선택 가능 심판</h2>
        </div>
      </div>

      <c:choose>
        <c:when test="${empty refereeList}">
          <div class="as-side-empty">
            ACTIVE 상태의 심판 계정이 없습니다.
            다음 단계에서 심판 계정 생성 기능을 붙입니다.
          </div>
        </c:when>
        <c:otherwise>
          <div class="as-ref-option-list">
            <c:forEach var="ref" items="${refereeList}">
              <div class="as-ref-option">
                <div class="as-ref-avatar">REF</div>
                <div class="as-ref-option-body">
                  <strong><c:out value="${ref.displayNickname}" /></strong>
                  <span>@<c:out value="${ref.loginId}" /> · <c:out value="${ref.displayPhone}" /></span>
                  <em>현재 배정 구장 <fmt:formatNumber value="${ref.assignedStadiumCount}" />개</em>
                </div>
              </div>
            </c:forEach>
          </div>
        </c:otherwise>
      </c:choose>
    </article>
  </aside>
</section>

</div>
<!-- /.as-stadium-form-page -->

<%@ include file="/WEB-INF/views/common/footer.jsp" %>