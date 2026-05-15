<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
═══════════════════════════════════════════════════════════════════
  USR-TEAM-07.02 / USR-TEAM-07.04
  클럽 게시판 작성/수정 공통 화면

  URL:
  - 작성 화면: /user/team/board/writeForm.do
  - 수정 화면: /user/team/board/updateForm.do

  submit:
  - 작성 처리: /user/team/board/write.do
  - 수정 처리: /user/team/board/update.do

  Action에서 전달하는 request attributes:
  - mode: write / update
  - board
  - clubNum
  - clubName
  - memberRole
  - isLeader
  - isWriter
  - currentCategory
  - formAction
  - cancelUrl
  - listUrl

  카테고리:
  - 1 = 자유
  - 2 = 공지사항
  - 3 = 전술토론

  삭제 정책:
  - 팀 게시판은 물리 삭제
  - status 사용 안 함

  이미지 input name:
  - image1
  - image2
  - image3

  수정 시 기존 이미지 삭제 checkbox name:
  - delete_image1
  - delete_image2
  - delete_image3
═══════════════════════════════════════════════════════════════════
--%>

<c:set var="pageTitle"  value="${mode eq 'update' ? '게시글 수정' : '게시글 작성'}" />
<c:set var="activeNav"  value="team" />
<c:set var="useSidebar" value="user" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="club-board" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<link rel="stylesheet" href="${ctx}/css/pages/club-board.css">

<c:if test="${empty mode}">
    <c:set var="mode" value="write" />
</c:if>

<c:if test="${empty currentCategory}">
    <c:set var="currentCategory" value="${board.category}" />
</c:if>

<c:if test="${empty currentCategory}">
    <c:set var="currentCategory" value="1" />
</c:if>

<c:set var="isUpdateMode" value="${mode eq 'update'}" />

<div class="tbf-page">

    <section class="tbf-hero">
        <div class="tbf-kicker">
            USR · TEAM · BOARD
        </div>

        <h1 class="tbf-title">
            <c:choose>
                <c:when test="${isUpdateMode}">
                    게시글 수정
                </c:when>
                <c:otherwise>
                    게시글 작성
                </c:otherwise>
            </c:choose>
        </h1>

        <div class="tbf-subtitle">
            <c:out value="${clubName}" /> 팀 게시글을 작성합니다.
        </div>
    </section>

    <form id="clubBoardForm"
          class="tbf-card tbf-form-card"
          action="${formAction}"
          method="post"
          enctype="multipart/form-data">

        <input type="hidden" name="club_num" value="${clubNum}">

        <c:if test="${isUpdateMode}">
            <input type="hidden" name="board_num" value="${board.boardNum}">
            <input type="hidden" name="category" value="${board.category}">
        </c:if>

        <%-- 기본 정보 --%>
        <section class="tbf-section">
            <div class="tbf-section-title">기본 정보</div>

            <div class="tbf-grid">
                <div class="tbf-field">
                    <label class="tbf-label">클럽</label>
                    <div class="tbf-readonly">
                        <c:out value="${clubName}" />
                    </div>
                </div>

                <div class="tbf-field">
                    <label class="tbf-label">작성 모드</label>
                    <div class="tbf-readonly">
                        <c:choose>
                            <c:when test="${isUpdateMode}">
                                수정 모드
                            </c:when>
                            <c:otherwise>
                                작성 모드
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </section>

        <%-- 카테고리 --%>
        <section class="tbf-section">
            <div class="tbf-section-title">카테고리</div>

            <c:choose>
                <c:when test="${isUpdateMode}">
                    <div class="tbf-alert tbf-alert-warning">
                        <span>⚠</span>
                        <div>
                            게시글 수정 시 카테고리는 변경할 수 없습니다.
                            현재 카테고리:
                            <c:choose>
                                <c:when test="${board.category eq 2}">
                                    <span class="tbf-badge tbf-badge-notice">공지사항</span>
                                </c:when>
                                <c:when test="${board.category eq 3}">
                                    <span class="tbf-badge tbf-badge-tactic">전술토론</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="tbf-badge tbf-badge-free">자유</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </c:when>

                <c:otherwise>
                    <div class="tbf-section-desc">
                        작성할 게시글의 카테고리를 선택하세요. 공지사항은 팀장만 선택할 수 있습니다.
                    </div>

                    <div class="tbf-category-list">
                        <label class="tbf-category-card">
                            <input type="radio"
                                   name="category"
                                   value="1"
                                   ${currentCategory eq 1 ? 'checked' : ''}>
                            <span class="tbf-category-box">
                                <span class="tbf-badge tbf-badge-free">자유</span>
                                <span class="tbf-category-name">자유</span>
                                <span class="tbf-category-desc">
                                    팀원 간 자유롭게 소통하는 게시글입니다.
                                </span>
                            </span>
                        </label>

                        <label class="tbf-category-card">
                            <input type="radio"
                                   name="category"
                                   value="2"
                                   ${currentCategory eq 2 ? 'checked' : ''}
                                   ${isLeader ? '' : 'disabled'}>
                            <span class="tbf-category-box">
                                <span class="tbf-badge tbf-badge-notice">공지사항</span>
                                <span class="tbf-category-name">공지사항</span>
                                <span class="tbf-category-desc">
                                    팀장이 팀원 전체에게 전달하는 고정 안내입니다.
                                </span>
                            </span>
                        </label>

                        <label class="tbf-category-card">
                            <input type="radio"
                                   name="category"
                                   value="3"
                                   ${currentCategory eq 3 ? 'checked' : ''}>
                            <span class="tbf-category-box">
                                <span class="tbf-badge tbf-badge-tactic">전술토론</span>
                                <span class="tbf-category-name">전술토론</span>
                                <span class="tbf-category-desc">
                                    포메이션, 역할, 경기 전략을 논의하는 게시글입니다.
                                </span>
                            </span>
                        </label>
                    </div>

                    <c:if test="${not isLeader}">
                        <div class="tbf-hint" style="margin-top:10px;">
                            일반 팀원은 공지사항을 작성할 수 없습니다.
                        </div>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </section>

        <%-- 제목/본문 --%>
        <section class="tbf-section">
            <div class="tbf-section-title">게시글 내용</div>

            <div class="tbf-grid">
                <div class="tbf-field tbf-field-full">
                    <label class="tbf-label" for="title">
                        제목
                        <span class="tbf-required">*</span>
                    </label>

                    <input id="title"
                           class="tbf-input"
                           type="text"
                           name="title"
                           maxlength="100"
                           value="${fn:escapeXml(board.title)}"
                           placeholder="제목을 입력하세요. 최대 100자">

                    <div id="titleCounter" class="tbf-counter">
                        0 / 100
                    </div>
                </div>

                <div class="tbf-field tbf-field-full">
                    <label class="tbf-label" for="content">
                        본문
                        <span class="tbf-required">*</span>
                    </label>

                    <textarea id="content"
                              class="tbf-textarea"
                              name="content"
                              maxlength="4000"
                              placeholder="본문을 입력하세요. 현재 DB 기준 최대 4000자"><c:out value="${board.content}" /></textarea>

                    <div id="contentCounter" class="tbf-counter">
                        0 / 4000
                    </div>

                    <div class="tbf-hint">
                        요구사항은 5000자이지만, 현재 DB 컬럼이 VARCHAR2(4000)이므로 1차 구현은 4000자로 제한합니다.
                    </div>
                </div>
            </div>
        </section>

        <%-- 이미지 첨부 --%>
        <section class="tbf-section">
            <div class="tbf-section-title">이미지 첨부</div>
            <div class="tbf-section-desc">
                jpg, jpeg, png 파일만 업로드할 수 있습니다. 이미지는 최대 3장, 파일당 최대 5MB입니다.
            </div>

            <div class="tbf-upload-grid">

                <%-- image1 --%>
                <div class="tbf-upload-box">
                    <label class="tbf-upload-label" for="image1">
                        이미지 1
                    </label>

                    <c:if test="${isUpdateMode and not empty board.image1}">
                        <div class="tbf-current-image">
                            <img src="${ctx}/upload/${fn:escapeXml(board.image1)}" alt="기존 이미지 1">
                            <div class="tbf-current-path">
                                <c:out value="${board.image1}" />
                            </div>
                        </div>

                        <label class="tbf-check">
                            <input type="checkbox" name="delete_image1" value="Y">
                            기존 이미지 삭제
                        </label>
                    </c:if>

                    <input id="image1"
                           class="tbf-file"
                           type="file"
                           name="image1"
                           accept=".jpg,.jpeg,.png,image/jpeg,image/png">

                    <div id="image1Name" class="tbf-file-name"></div>
                </div>

                <%-- image2 --%>
                <div class="tbf-upload-box">
                    <label class="tbf-upload-label" for="image2">
                        이미지 2
                    </label>

                    <c:if test="${isUpdateMode and not empty board.image2}">
                        <div class="tbf-current-image">
                            <img src="${ctx}/upload/${fn:escapeXml(board.image2)}" alt="기존 이미지 2">
                            <div class="tbf-current-path">
                                <c:out value="${board.image2}" />
                            </div>
                        </div>

                        <label class="tbf-check">
                            <input type="checkbox" name="delete_image2" value="Y">
                            기존 이미지 삭제
                        </label>
                    </c:if>

                    <input id="image2"
                           class="tbf-file"
                           type="file"
                           name="image2"
                           accept=".jpg,.jpeg,.png,image/jpeg,image/png">

                    <div id="image2Name" class="tbf-file-name"></div>
                </div>

                <%-- image3 --%>
                <div class="tbf-upload-box">
                    <label class="tbf-upload-label" for="image3">
                        이미지 3
                    </label>

                    <c:if test="${isUpdateMode and not empty board.image3}">
                        <div class="tbf-current-image">
                            <img src="${ctx}/upload/${fn:escapeXml(board.image3)}" alt="기존 이미지 3">
                            <div class="tbf-current-path">
                                <c:out value="${board.image3}" />
                            </div>
                        </div>

                        <label class="tbf-check">
                            <input type="checkbox" name="delete_image3" value="Y">
                            기존 이미지 삭제
                        </label>
                    </c:if>

                    <input id="image3"
                           class="tbf-file"
                           type="file"
                           name="image3"
                           accept=".jpg,.jpeg,.png,image/jpeg,image/png">

                    <div id="image3Name" class="tbf-file-name"></div>
                </div>
            </div>

            <c:if test="${isUpdateMode}">
                <div class="tbf-alert" style="margin-top:16px;">
                    <span>ℹ</span>
                    <div>
                        새 이미지를 선택하면 같은 위치의 기존 이미지가 교체됩니다.
                        기존 이미지만 삭제하려면 “기존 이미지 삭제”를 체크하고 저장하세요.
                    </div>
                </div>
            </c:if>
        </section>

        <%-- 버튼 --%>
        <div class="tbf-actions">
            <div class="tbf-actions-left">
                <a class="tbf-btn tbf-btn-ghost"
                   href="${ctx}/user/team/board/list.do?club_num=${clubNum}&category=${currentCategory}">
                    목록
                </a>
            </div>

            <div class="tbf-actions-right">
                <a class="tbf-btn tbf-btn-outline"
                   href="${cancelUrl}">
                    취소
                </a>

                <button type="submit"
                        class="tbf-btn ${isUpdateMode ? 'tbf-btn-primary' : 'tbf-btn-accent'}">
                    <c:choose>
                        <c:when test="${isUpdateMode}">
                            수정 완료
                        </c:when>
                        <c:otherwise>
                            작성 완료
                        </c:otherwise>
                    </c:choose>
                </button>
            </div>
        </div>
    </form>
</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
    const form = document.getElementById('clubBoardForm');
    const title = document.getElementById('title');
    const content = document.getElementById('content');

    const titleCounter = document.getElementById('titleCounter');
    const contentCounter = document.getElementById('contentCounter');

    const MAX_TITLE = 100;
    const MAX_CONTENT = 4000;
    const MAX_FILE_SIZE = 5 * 1024 * 1024;
    const ALLOWED_EXT = /\.(jpg|jpeg|png)$/i;

    function updateCounter(input, counter, max) {
        if (!input || !counter) {
            return;
        }

        const length = input.value.length;
        counter.textContent = length + ' / ' + max;

        if (length > max) {
            counter.classList.add('over');
        } else {
            counter.classList.remove('over');
        }
    }

    function bindCounter(input, counter, max) {
        if (!input || !counter) {
            return;
        }

        updateCounter(input, counter, max);

        input.addEventListener('input', function () {
            updateCounter(input, counter, max);
        });
    }

    bindCounter(title, titleCounter, MAX_TITLE);
    bindCounter(content, contentCounter, MAX_CONTENT);

    function validateFileInput(fileInput, nameBoxId) {
        if (!fileInput) {
            return true;
        }

        const nameBox = document.getElementById(nameBoxId);

        fileInput.addEventListener('change', function () {
            if (nameBox) {
                nameBox.textContent = '';
            }

            if (!fileInput.files || fileInput.files.length === 0) {
                return;
            }

            const file = fileInput.files[0];

            if (!ALLOWED_EXT.test(file.name)) {
                alert('이미지는 jpg, jpeg, png 형식만 업로드할 수 있습니다.');
                fileInput.value = '';
                return;
            }

            if (file.size > MAX_FILE_SIZE) {
                alert('이미지는 파일당 최대 5MB까지 업로드할 수 있습니다.');
                fileInput.value = '';
                return;
            }

            if (nameBox) {
                nameBox.textContent = '선택됨: ' + file.name;
            }
        });

        return true;
    }

    validateFileInput(document.getElementById('image1'), 'image1Name');
    validateFileInput(document.getElementById('image2'), 'image2Name');
    validateFileInput(document.getElementById('image3'), 'image3Name');

    if (form) {
        form.addEventListener('submit', function (event) {
            const cleanTitle = title.value.trim();
            const cleanContent = content.value.trim();

            if (cleanTitle.length === 0) {
                alert('제목을 입력하세요.');
                title.focus();
                event.preventDefault();
                return;
            }

            if (cleanTitle.length > MAX_TITLE) {
                alert('제목은 최대 100자까지 입력할 수 있습니다.');
                title.focus();
                event.preventDefault();
                return;
            }

            if (cleanContent.length === 0) {
                alert('본문을 입력하세요.');
                content.focus();
                event.preventDefault();
                return;
            }

            if (cleanContent.length > MAX_CONTENT) {
                alert('본문은 현재 DB 기준 최대 4000자까지 입력할 수 있습니다.');
                content.focus();
                event.preventDefault();
                return;
            }

            const categoryInputs = form.querySelectorAll('input[name="category"]');
            let hasCategory = false;

            for (let i = 0; i < categoryInputs.length; i++) {
                if (categoryInputs[i].checked || categoryInputs[i].type === 'hidden') {
                    hasCategory = true;
                    break;
                }
            }

            if (!hasCategory) {
                alert('카테고리를 선택하세요.');
                event.preventDefault();
            }
        });
    }
});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>