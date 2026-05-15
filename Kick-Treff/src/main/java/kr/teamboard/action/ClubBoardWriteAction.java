package kr.teamboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.util.ClubBoardFileUtil;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 글 작성 처리 Action
 *
 * URL:
 * - /user/team/board/write.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 가능
 *
 * 공지사항 작성:
 * - 팀장만 가능
 *
 * 처리:
 * - 입력값 검증
 * - 이미지 업로드
 * - post INSERT
 * - 공지사항이면 팀원 알림 생성
 * - 작성 완료 후 상세 페이지 redirect
 *
 * 삭제 정책:
 * - 팀 게시판은 물리 삭제
 * - status 사용 안 함
 */
public class ClubBoardWriteAction implements Action {

    @Override
    public String execute(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        // 1. 로그인 체크
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = ClubBoardActionSupport.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        // 2. multipart/form-data 체크
        // 이미지 첨부가 없는 글이어도 form 자체는 multipart/form-data로 전송해야 한다.
        String contentType = request.getContentType();

        if (contentType == null
                || !contentType.toLowerCase().startsWith("multipart/form-data")) {

            return ClubBoardActionSupport.alert(
                    request,
                    "잘못된 요청입니다. 게시글 작성 폼을 통해 다시 시도하세요.",
                    request.getContextPath() + "/user/team/board/list.do");
        }

        ClubBoardDAO dao = ClubBoardDAO.getInstance();

        // 3. 클럽 번호 결정
        int clubNum = ClubBoardActionSupport.resolveClubNum(
                request,
                dao,
                userNum);

        // 4. 클럽 소속 여부 체크
        String denied = ClubBoardActionSupport.requireClubMember(
                request,
                dao,
                clubNum,
                userNum);

        if (denied != null) {
            return denied;
        }

        // 5. 카테고리 파싱
        // 1 = 자유
        // 2 = 공지사항
        // 3 = 전술토론
        int category = ClubBoardActionSupport.parseWriteCategory(
                request.getParameter("category"));

        // 6. 공지사항 작성 권한 체크
        String noticeDenied = ClubBoardActionSupport.requireNoticeWritePermission(
                request,
                dao,
                clubNum,
                userNum,
                category);

        if (noticeDenied != null) {
            return noticeDenied;
        }

        // 7. 입력값 검증
        String title = ClubBoardActionSupport.trim(
                request.getParameter("title"));

        String content = ClubBoardActionSupport.trim(
                request.getParameter("content"));

        String validationMessage = ClubBoardActionSupport.validatePost(
                title,
                content);

        if (validationMessage != null) {
            return ClubBoardActionSupport.alert(
                    request,
                    validationMessage,
                    request.getContextPath()
                            + "/user/team/board/writeForm.do?club_num="
                            + clubNum
                            + "&category="
                            + category);
        }

        String[] images = null;

        try {
            // 8. 이미지 업로드
            // image1, image2, image3 input을 처리한다.
            images = ClubBoardFileUtil.uploadBoardImages(request);

            // 9. VO 생성
            ClubBoardVO board = new ClubBoardVO();

            board.setUserNum(userNum);
            board.setClubNum(clubNum);
            board.setCategory(category);
            board.setTitle(title);
            board.setContent(content);

            board.setImage1(images[0]);
            board.setImage2(images[1]);
            board.setImage3(images[2]);

            // 10. DB INSERT
            int boardNum = dao.insertBoard(board);

            // 11. 작성 완료 후 상세 페이지로 이동
            return "redirect:/user/team/board/detail.do?club_num="
                    + clubNum
                    + "&board_num="
                    + boardNum;

        } catch (IllegalArgumentException e) {
            // 이미지 확장자/용량 검증 실패
            return ClubBoardActionSupport.alert(
                    request,
                    e.getMessage(),
                    request.getContextPath()
                            + "/user/team/board/writeForm.do?club_num="
                            + clubNum
                            + "&category="
                            + category);

        } catch (Exception e) {
            // DB INSERT 실패 등으로 이미 업로드된 파일이 있다면 삭제
            if (images != null) {
                ClubBoardFileUtil.removeBoardImages(request, images);
            }

            throw e;
        }
    }
}