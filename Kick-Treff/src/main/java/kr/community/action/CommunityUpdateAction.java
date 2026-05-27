package kr.community.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.community.util.CommunityImageUtil;
import kr.community.vo.CommunityVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;

public class CommunityUpdateAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        long userNum = getLoginUserNum(request);

        if (userNum <= 0) {
            return "redirect:/users/loginUserForm.do";
        }

        UsersVO loginUser = (UsersVO) request.getSession().getAttribute("loginUser");

        if (loginUser != null && loginUser.getRole() == 3) {
            return alert(
                    request,
                    "심판 계정은 게시글을 수정할 수 없습니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return alert(
                    request,
                    "잘못된 요청입니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        long boardNum = parseLong(request.getParameter("board_num"));

        if (boardNum <= 0) {
            boardNum = parseLong(request.getParameter("boardNum"));
        }

        if (boardNum <= 0) {
            return alert(
                    request,
                    "잘못된 게시글 접근입니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        CommunityDAO dao = CommunityDAO.getInstance();

        CommunityVO oldBoard = dao.getBoardDetail(boardNum);

        if (oldBoard == null) {
            return alert(
                    request,
                    "존재하지 않는 게시글입니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        if (oldBoard.getUser_num() != userNum) {
            return alert(
                    request,
                    "게시글 작성자만 수정할 수 있습니다.",
                    request.getContextPath() + "/com/community/detail.do?board_num=" + boardNum
            );
        }

        int category = parseInt(request.getParameter("category"), 0);
        String title = trim(request.getParameter("title"));
        String content = trim(request.getParameter("content"));

        if (category < 0 || category > 3) {
            category = 0;
        }

        if (title.length() == 0) {
            return alert(
                    request,
                    "제목을 입력하세요.",
                    request.getContextPath() + "/com/community/updateForm.do?boardNum=" + boardNum
            );
        }

        if (title.length() > 50) {
            return alert(
                    request,
                    "제목은 최대 50자까지 입력할 수 있습니다.",
                    request.getContextPath() + "/com/community/updateForm.do?boardNum=" + boardNum
            );
        }

        if (content.length() == 0) {
            return alert(
                    request,
                    "본문을 입력하세요.",
                    request.getContextPath() + "/com/community/updateForm.do?boardNum=" + boardNum
            );
        }

        if (content.length() > 4000) {
            return alert(
                    request,
                    "본문은 최대 4000자까지 입력할 수 있습니다.",
                    request.getContextPath() + "/com/community/updateForm.do?boardNum=" + boardNum
            );
        }

        String[] oldImages = {
                oldBoard.getImage1(),
                oldBoard.getImage2(),
                oldBoard.getImage3()
        };

        String[] newImages = new String[3];
        String[] finalImages = new String[3];

        try {
            newImages[0] = CommunityImageUtil.uploadImage(request, "image1");
            newImages[1] = CommunityImageUtil.uploadImage(request, "image2");
            newImages[2] = CommunityImageUtil.uploadImage(request, "image3");

            finalImages[0] = CommunityImageUtil.makeFinalImageName(
                    oldImages[0],
                    newImages[0],
                    CommunityImageUtil.isDeleteChecked(request, "deleteImage1")
            );

            finalImages[1] = CommunityImageUtil.makeFinalImageName(
                    oldImages[1],
                    newImages[1],
                    CommunityImageUtil.isDeleteChecked(request, "deleteImage2")
            );

            finalImages[2] = CommunityImageUtil.makeFinalImageName(
                    oldImages[2],
                    newImages[2],
                    CommunityImageUtil.isDeleteChecked(request, "deleteImage3")
            );

            CommunityVO board = new CommunityVO();
            board.setBoard_num(boardNum);
            board.setUser_num(userNum);
            board.setCategory(category);
            board.setTitle(title);
            board.setContent(content);
            board.setImage1(finalImages[0]);
            board.setImage2(finalImages[1]);
            board.setImage3(finalImages[2]);

            int result = dao.updateBoard(board);

            if (result <= 0) {
                CommunityImageUtil.removeImages(request, newImages);

                return alert(
                        request,
                        "게시글 수정에 실패했습니다.",
                        request.getContextPath() + "/com/community/detail.do?board_num=" + boardNum
                );
            }

            CommunityImageUtil.removeReplacedOrDeletedImages(request, oldImages, finalImages);

            request.getSession().setAttribute("resultMsg", "게시글이 수정되었습니다.");

            return "redirect:/com/community/detail.do?board_num=" + boardNum;

        } catch (IllegalArgumentException e) {
            CommunityImageUtil.removeImages(request, newImages);

            return alert(
                    request,
                    e.getMessage(),
                    request.getContextPath() + "/com/community/updateForm.do?boardNum=" + boardNum
            );
        } catch (Exception e) {
            CommunityImageUtil.removeImages(request, newImages);
            throw e;
        }
    }

    private long getLoginUserNum(HttpServletRequest request) {
        Object userNum = request.getSession().getAttribute("user_num");

        if (userNum instanceof Number) {
            return ((Number) userNum).longValue();
        }

        try {
            return Long.parseLong(String.valueOf(userNum));
        } catch (Exception e) {
            return 0;
        }
    }

    private long parseLong(String value) {
        try {
            if (value == null || value.trim().length() == 0) {
                return 0;
            }

            return Long.parseLong(value.trim());
        } catch (Exception e) {
            return 0;
        }
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());
        } catch (Exception e) {
            return defaultValue;
        }
    }

    private String trim(String value) {
        if (value == null) {
            return "";
        }

        return value.trim();
    }

    private String alert(HttpServletRequest request, String message, String url) {
        request.setAttribute("notice_msg", message);
        request.setAttribute("notice_url", url);
        return "common/alert_view.jsp";
    }
}