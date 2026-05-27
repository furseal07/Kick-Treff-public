package kr.community.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.controller.Action;
import kr.users.vo.UsersVO;

public class CommunityCommentWriteAction implements Action {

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
                    "심판 계정은 커뮤니티 댓글을 작성할 수 없습니다.",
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

        String content = request.getParameter("content");

        if (content != null) {
            content = content.trim();
        }

        if (content == null || content.length() == 0) {
            return alert(
                    request,
                    "댓글 내용을 입력하세요.",
                    request.getContextPath() + "/com/community/detail.do?board_num=" + boardNum
            );
        }

        if (content.length() > 500) {
            return alert(
                    request,
                    "댓글은 최대 500자까지 입력할 수 있습니다.",
                    request.getContextPath() + "/com/community/detail.do?board_num=" + boardNum
            );
        }

        CommunityDAO dao = CommunityDAO.getInstance();

        int result = dao.insertComment(boardNum, userNum, content);

        if (result <= 0) {
            return alert(
                    request,
                    "댓글을 등록할 수 없습니다.",
                    request.getContextPath() + "/com/community/detail.do?board_num=" + boardNum
            );
        }

        return "redirect:/com/community/detail.do?board_num=" + boardNum;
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

    private String alert(HttpServletRequest request, String message, String url) {
        request.setAttribute("notice_msg", message);
        request.setAttribute("notice_url", url);
        return "common/alert_view.jsp";
    }
}