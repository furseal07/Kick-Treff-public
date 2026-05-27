<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="게시글 수정" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss" value="community-detail.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:if test="${empty post and not empty community}">
  <c:set var="post" value="${community}" />
</c:if>

<c:choose>
  <c:when test="${not empty post and post.category eq 1}">
    <c:set var="commActive" value="recruit" />
  </c:when>
  <c:when test="${not empty post and post.category eq 2}">
    <c:set var="commActive" value="info" />
  </c:when>
  <c:when test="${not empty post and post.category eq 3}">
    <c:set var="commActive" value="review" />
  </c:when>
  <c:otherwise>
    <c:set var="commActive" value="free" />
  </c:otherwise>
</c:choose>

<div class="cd-page">

  <%@ include file="/WEB-INF/views/common/sidebar_community.jsp" %>

  <section class="cd-main">
    <nav class="cd-breadcrumb" aria-label="현재 위치">
      <a href="${ctx}/main/main.do">HOME</a>
      <span>/</span>
      <a href="${ctx}/com/community/list.do">COMMUNITY</a>
      <span>/</span>
      <strong>UPDATE</strong>
    </nav>

    <c:choose>
      <c:when test="${empty post}">
        <section class="cd-empty-card">
          <div class="cd-empty-icon">⚽</div>
          <h2 class="cd-empty-title">수정할 게시글을 찾을 수 없습니다</h2>
          <p class="cd-empty-desc">삭제되었거나 존재하지 않는 게시글입니다.</p>
          <a class="cd-btn cd-btn-primary" href="${ctx}/com/community/list.do">목록으로 이동</a>
        </section>
      </c:when>

      <c:otherwise>
        <article class="cd-article cd-update-article">
          <header class="cd-article-head">
            <div class="cd-badge-row">
              <span class="cd-badge cd-badge-lime">게시글 수정</span>
              <span class="cd-badge">BOARD #<c:out value="${post.board_num}" /></span>
            </div>

            <div class="cd-title-row">
              <h2 class="cd-title">게시글 수정</h2>
            </div>
          </header>

			<form id="communityUpdateForm"
			      class="cd-update-form"
			      action="${ctx}/com/community/update.do"
			      method="post"
			      enctype="multipart/form-data">

            <input type="hidden" name="boardNum" value="${post.board_num}">
            <input type="hidden" name="board_num" value="${post.board_num}">

            <div class="cd-form-group">
              <label class="cd-form-label" for="category">카테고리</label>

              <select class="cd-form-select" id="category" name="category">
                <option value="0" ${post.category eq 0 ? 'selected' : ''}>자유</option>
                <option value="1" ${post.category eq 1 ? 'selected' : ''}>팀원 모집</option>
                <option value="2" ${post.category eq 2 ? 'selected' : ''}>정보</option>
                <option value="3" ${post.category eq 3 ? 'selected' : ''}>경기 후기</option>
              </select>
            </div>

            <div class="cd-form-group">
              <label class="cd-form-label" for="title">제목</label>

              <input type="text"
                     class="cd-form-input"
                     id="title"
                     name="title"
                     maxlength="50"
                     value="${fn:escapeXml(post.title)}"
                     placeholder="제목을 입력하세요">
              <div class="cd-form-help">
                <span>최대 50자</span>
                <span id="titleCounter">0 / 50</span>
              </div>
            </div>

            <div class="cd-form-group">
              <label class="cd-form-label" for="content">본문</label>

              <textarea class="cd-form-textarea"
                        id="content"
                        name="content"
                        maxlength="4000"
                        placeholder="본문을 입력하세요"><c:out value="${post.content}" /></textarea>
              <div class="cd-form-help">
                <span>최대 4000자</span>
                <span id="contentCounter">0 / 4000</span>
              </div>
            </div>

			<div class="cd-form-group">
			  <div class="cd-form-label">첨부 이미지</div>
			
			  <p class="cd-form-desc">
			    이미지는 최대 3장까지 첨부할 수 있습니다. jpg, jpeg, png 형식만 가능하며, 파일당 최대 5MB까지 업로드할 수 있습니다.
			  </p>
			
			  <div class="cd-image-edit-grid">
			
			    <%-- 이미지 1 --%>
			    <div class="cd-image-edit-card">
			      <div class="cd-image-edit-head">
			        <strong>이미지 1</strong>
			        <span>대표 첨부</span>
			      </div>
			
			      <c:choose>
			        <c:when test="${not empty post.image1}">
			          <a class="cd-image-edit-preview"
			             href="${ctx}/upload/community/${fn:escapeXml(post.image1)}"
			             target="_blank"
			             rel="noopener">
			            <img src="${ctx}/upload/community/${fn:escapeXml(post.image1)}"
			                 alt="기존 이미지 1">
			          </a>
			
			          <div class="cd-image-edit-current">
			            <span><c:out value="${post.image1}" /></span>
			
			            <label class="cd-image-delete-check">
			              <input type="checkbox" name="deleteImage1" value="Y">
			              삭제
			            </label>
			          </div>
			        </c:when>
			
			        <c:otherwise>
			          <div class="cd-image-empty-preview">
			            <span>NO IMAGE</span>
			          </div>
			        </c:otherwise>
			      </c:choose>
			
			      <label class="cd-file-label">
			        <input type="file"
			               name="image1"
			               accept="image/jpeg,image/png">
			        <span>새 이미지 선택</span>
			      </label>
			
			      <div class="cd-selected-file" data-file-name="image1">선택된 파일 없음</div>
			    </div>
			
			    <%-- 이미지 2 --%>
			    <div class="cd-image-edit-card">
			      <div class="cd-image-edit-head">
			        <strong>이미지 2</strong>
			        <span>추가 첨부</span>
			      </div>
			
			      <c:choose>
			        <c:when test="${not empty post.image2}">
			          <a class="cd-image-edit-preview"
			             href="${ctx}/upload/community/${fn:escapeXml(post.image2)}"
			             target="_blank"
			             rel="noopener">
			            <img src="${ctx}/upload/community/${fn:escapeXml(post.image2)}"
			                 alt="기존 이미지 2">
			          </a>
			
			          <div class="cd-image-edit-current">
			            <span><c:out value="${post.image2}" /></span>
			
			            <label class="cd-image-delete-check">
			              <input type="checkbox" name="deleteImage2" value="Y">
			              삭제
			            </label>
			          </div>
			        </c:when>
			
			        <c:otherwise>
			          <div class="cd-image-empty-preview">
			            <span>NO IMAGE</span>
			          </div>
			        </c:otherwise>
			      </c:choose>
			
			      <label class="cd-file-label">
			        <input type="file"
			               name="image2"
			               accept="image/jpeg,image/png">
			        <span>새 이미지 선택</span>
			      </label>
			
			      <div class="cd-selected-file" data-file-name="image2">선택된 파일 없음</div>
			    </div>
			
			    <%-- 이미지 3 --%>
			    <div class="cd-image-edit-card">
			      <div class="cd-image-edit-head">
			        <strong>이미지 3</strong>
			        <span>추가 첨부</span>
			      </div>
			
			      <c:choose>
			        <c:when test="${not empty post.image3}">
			          <a class="cd-image-edit-preview"
			             href="${ctx}/upload/community/${fn:escapeXml(post.image3)}"
			             target="_blank"
			             rel="noopener">
			            <img src="${ctx}/upload/community/${fn:escapeXml(post.image3)}"
			                 alt="기존 이미지 3">
			          </a>
			
			          <div class="cd-image-edit-current">
			            <span><c:out value="${post.image3}" /></span>
			
			            <label class="cd-image-delete-check">
			              <input type="checkbox" name="deleteImage3" value="Y">
			              삭제
			            </label>
			          </div>
			        </c:when>
			
			        <c:otherwise>
			          <div class="cd-image-empty-preview">
			            <span>NO IMAGE</span>
			          </div>
			        </c:otherwise>
			      </c:choose>
			
			      <label class="cd-file-label">
			        <input type="file"
			               name="image3"
			               accept="image/jpeg,image/png">
			        <span>새 이미지 선택</span>
			      </label>
			
			      <div class="cd-selected-file" data-file-name="image3">선택된 파일 없음</div>
			    </div>
			
			  </div>
			</div>

            <div class="cd-update-actions">
              <a class="cd-btn cd-btn-ghost"
                 href="${ctx}/com/community/detail.do?board_num=${post.board_num}">
                취소
              </a>

              <button type="submit" class="cd-btn cd-btn-primary">
                수정 완료
              </button>
            </div>
          </form>
        </article>
      </c:otherwise>
    </c:choose>
  </section>

  <aside class="cd-right" aria-label="커뮤니티 부가 정보">
    <section class="cd-side-block">
      <h2 class="cd-side-title">수정 안내</h2>

      <div class="cd-guide-card">
        <div class="cd-guide-icon">✏</div>
        <div class="cd-guide-title">작성자 본인만 수정할 수 있습니다</div>
        <p>제목, 카테고리, 본문을 수정할 수 있으며 저장 후 상세 페이지에 수정됨 표시가 노출됩니다.</p>
      </div>
    </section>

    <section class="cd-side-block">
      <h2 class="cd-side-title">QUICK LINKS</h2>

      <div class="cd-quick-list">
        <a class="cd-quick-item" href="${ctx}/com/community/list.do">자유게시판 목록 <span>→</span></a>
        <a class="cd-quick-item" href="${ctx}/com/community/detail.do?board_num=${post.board_num}">상세로 돌아가기 <span>→</span></a>
      </div>
    </section>
  </aside>
</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
  var form = document.getElementById('communityUpdateForm');
  var title = document.getElementById('title');
  var content = document.getElementById('content');
  var titleCounter = document.getElementById('titleCounter');
  var contentCounter = document.getElementById('contentCounter');

  var imageInputs = document.querySelectorAll('input[type="file"][name^="image"]');
  var MAX_IMAGE_SIZE = 5 * 1024 * 1024;
  var ALLOWED_IMAGE_TYPES = ['image/jpeg', 'image/png'];

  function updateCounter(input, counter, max) {
    if (!input || !counter) return;

    counter.textContent = input.value.length + ' / ' + max;
    counter.classList.toggle('over', input.value.length > max);
  }

  if (title) {
    updateCounter(title, titleCounter, 50);
    title.addEventListener('input', function () {
      updateCounter(title, titleCounter, 50);
    });
  }

  if (content) {
    updateCounter(content, contentCounter, 4000);
    content.addEventListener('input', function () {
      updateCounter(content, contentCounter, 4000);
    });
  }

  imageInputs.forEach(function (input) {
    input.addEventListener('change', function () {
      var target = document.querySelector('[data-file-name="' + input.name + '"]');

      if (!target) {
        return;
      }

      if (input.files && input.files.length > 0) {
        target.textContent = input.files[0].name;
        target.classList.add('selected');
      } else {
        target.textContent = '선택된 파일 없음';
        target.classList.remove('selected');
      }
    });
  });

  if (form) {
    form.addEventListener('submit', function (event) {
      var titleValue = title.value.trim();
      var contentValue = content.value.trim();

      if (titleValue.length === 0) {
        alert('제목을 입력하세요.');
        title.focus();
        event.preventDefault();
        return;
      }

      if (titleValue.length > 50) {
        alert('제목은 최대 50자까지 입력할 수 있습니다.');
        title.focus();
        event.preventDefault();
        return;
      }

      if (contentValue.length === 0) {
        alert('본문을 입력하세요.');
        content.focus();
        event.preventDefault();
        return;
      }

      if (contentValue.length > 4000) {
        alert('본문은 최대 4000자까지 입력할 수 있습니다.');
        content.focus();
        event.preventDefault();
        return;
      }

      for (var i = 0; i < imageInputs.length; i++) {
        var input = imageInputs[i];

        if (!input.files || input.files.length === 0) {
          continue;
        }

        var file = input.files[0];

        if (ALLOWED_IMAGE_TYPES.indexOf(file.type) === -1) {
          alert('이미지는 jpg, jpeg, png 형식만 업로드할 수 있습니다.');
          input.focus();
          event.preventDefault();
          return;
        }

        if (file.size > MAX_IMAGE_SIZE) {
          alert('이미지는 파일당 최대 5MB까지 업로드할 수 있습니다.');
          input.focus();
          event.preventDefault();
          return;
        }
      }
    });
  }
});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>