package kr.teamboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.util.ClubBoardFileUtil;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 글 수정 처리 Action
 *
 * URL:
 * - /user/team/board/update.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 가능
 * - 게시글 작성자 본인만 가능
 *
 * 수정 가능:
 * - 제목
 * - 본문
 * - 첨부 이미지
 *
 * 수정 불가:
 * - 카테고리
 * - 작성자
 * - 작성일
 *
 * 삭제 정책:
 * - 팀 게시판은 물리 삭제
 * - status 사용 안 함
 */
public class ClubBoardUpdateAction implements Action {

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
        String contentType = request.getContentType();

        if (contentType == null
                || !contentType.toLowerCase().startsWith("multipart/form-data")) {

            return ClubBoardActionSupport.alert(
                    request,
                    "잘못된 요청입니다. 게시글 수정 폼을 통해 다시 시도하세요.",
                    request.getContextPath() + "/user/team/board/list.do");
        }

        ClubBoardDAO dao = ClubBoardDAO.getInstance();

        // 3. 게시글 번호 확인
        int boardNum = ClubBoardActionSupport.parseInt(
                request.getParameter("board_num"),
                0);

        int requestClubNum = ClubBoardActionSupport.parseInt(
                request.getParameter("club_num"),
                0);

        if (boardNum <= 0) {
            return ClubBoardActionSupport.alert(
                    request,
                    "잘못된 게시글 접근입니다.",
                    getFallbackListUrl(request, requestClubNum));
        }

        // 4. 기존 게시글 조회
        ClubBoardVO oldBoard = dao.getBoard(boardNum);

        if (oldBoard == null) {
            return ClubBoardActionSupport.alert(
                    request,
                    "존재하지 않는 게시글입니다.",
                    getFallbackListUrl(request, requestClubNum));
        }

        int clubNum = oldBoard.getClubNum();

        // URL의 club_num 조작 방지
        if (requestClubNum > 0 && requestClubNum != clubNum) {
            return ClubBoardActionSupport.alert(
                    request,
                    "해당 클럽의 게시글이 아닙니다.",
                    request.getContextPath()
                            + "/user/team/board/list.do?club_num="
                            + requestClubNum);
        }

        // 5. 클럽 소속 여부 체크
        String denied = ClubBoardActionSupport.requireClubMember(
                request,
                dao,
                clubNum,
                userNum);

        if (denied != null) {
            return denied;
        }

        // 6. 작성자 본인 여부 체크
        String writerDenied = ClubBoardActionSupport.requireBoardWriter(
                request,
                oldBoard,
                userNum);

        if (writerDenied != null) {
            return writerDenied;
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
                            + "/user/team/board/updateForm.do?club_num="
                            + clubNum
                            + "&board_num="
                            + boardNum);
        }

        String[] newImages = null;

        String[] originalOldImages = {
                oldBoard.getImage1(),
                oldBoard.getImage2(),
                oldBoard.getImage3()
        };

        String[] keepOldImages = {
                oldBoard.getImage1(),
                oldBoard.getImage2(),
                oldBoard.getImage3()
        };

        try {
            // 8. 기존 이미지 삭제 체크 처리
            // JSP checkbox name:
            // - delete_image1
            // - delete_image2
            // - delete_image3
            //
            // 체크된 이미지는 새 이미지가 없으면 null로 저장된다.
            if (isChecked(request.getParameter("delete_image1"))) {
                keepOldImages[0] = null;
            }

            if (isChecked(request.getParameter("delete_image2"))) {
                keepOldImages[1] = null;
            }

            if (isChecked(request.getParameter("delete_image3"))) {
                keepOldImages[2] = null;
            }

            // 9. 새 이미지 업로드
            // input name:
            // - image1
            // - image2
            // - image3
            newImages = ClubBoardFileUtil.uploadBoardImages(request);

            // 10. 최종 이미지 결정
            // 새 이미지가 있으면 새 이미지 사용,
            // 새 이미지가 없으면 keepOldImages 값 유지.
            String[] finalImages = ClubBoardFileUtil.mergeImages(
                    keepOldImages,
                    newImages);

            // 11. 수정 VO 생성
            ClubBoardVO board = new ClubBoardVO();

            board.setBoardNum(boardNum);
            board.setUserNum(userNum);
            board.setClubNum(clubNum);

            // 카테고리는 수정하지 않는다.
            board.setCategory(oldBoard.getCategory());

            board.setTitle(title);
            board.setContent(content);

            board.setImage1(finalImages[0]);
            board.setImage2(finalImages[1]);
            board.setImage3(finalImages[2]);

            // 12. DB UPDATE
            int result = dao.updateBoard(board);

            if (result <= 0) {
                // DB 수정 실패 시 새로 업로드된 파일 삭제
                if (newImages != null) {
                    ClubBoardFileUtil.removeBoardImages(request, newImages);
                }

                return ClubBoardActionSupport.alert(
                        request,
                        "게시글 수정 권한이 없거나 수정할 게시글이 없습니다.",
                        request.getContextPath()
                                + "/user/team/board/detail.do?club_num="
                                + clubNum
                                + "&board_num="
                                + boardNum);
            }

            // 13. 교체되었거나 삭제 체크된 기존 이미지 파일 삭제
            ClubBoardFileUtil.removeReplacedImages(
                    request,
                    originalOldImages,
                    finalImages);

            // 14. 수정 완료 후 상세 페이지 이동
            return "redirect:/user/team/board/detail.do?club_num="
                    + clubNum
                    + "&board_num="
                    + boardNum;

        } catch (IllegalArgumentException e) {
            // 이미지 확장자/용량 검증 실패
            if (newImages != null) {
                ClubBoardFileUtil.removeBoardImages(request, newImages);
            }

            return ClubBoardActionSupport.alert(
                    request,
                    e.getMessage(),
                    request.getContextPath()
                            + "/user/team/board/updateForm.do?club_num="
                            + clubNum
                            + "&board_num="
                            + boardNum);

        } catch (Exception e) {
            // DB 오류 등 예외 발생 시 새로 업로드된 파일 삭제
            if (newImages != null) {
                ClubBoardFileUtil.removeBoardImages(request, newImages);
            }

            throw e;
        }
    }

    /**
     * checkbox 체크 여부 확인.
     *
     * HTML checkbox는 체크되면 보통 "on" 값이 넘어온다.
     * JSP에서 value="Y"로 줄 수도 있어서 둘 다 허용한다.
     */
    private boolean isChecked(String value) {
        if (value == null) {
            return false;
        }

        String cleanValue = value.trim();

        return "on".equalsIgnoreCase(cleanValue)
                || "Y".equalsIgnoreCase(cleanValue)
                || "true".equalsIgnoreCase(cleanValue)
                || "1".equals(cleanValue);
    }

    /**
     * 게시글 번호가 잘못되었거나 존재하지 않을 때 돌아갈 URL.
     */
    private String getFallbackListUrl(
            HttpServletRequest request,
            int clubNum) {

        if (clubNum > 0) {
            return request.getContextPath()
                    + "/user/team/board/list.do?club_num="
                    + clubNum;
        }

        return request.getContextPath() + "/user/team/list.do";
    }
}