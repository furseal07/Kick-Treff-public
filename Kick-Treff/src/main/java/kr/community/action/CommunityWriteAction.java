package kr.community.action;

import java.io.File;
import java.util.UUID;

import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import kr.controller.Action;
import kr.community.dao.CommunityDAO;
import kr.community.vo.CommunityVO;

@MultipartConfig(
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 20 * 1024 * 1024
)
public class CommunityWriteAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
    	System.out.println("contentType = " + request.getContentType());

    	try {
    	    System.out.println("parts size = " + request.getParts().size());
    	} catch (Exception e) {
    	    System.out.println("getParts 오류 = " + e.getMessage());
    	}
        HttpSession session = request.getSession();
        Object userObj = session.getAttribute("user_num");

        if (userObj == null) {
            return "redirect:/users/loginUserForm.do";
        }

        long user_num = ((Number)userObj).longValue();

        String uploadPath = request.getServletContext().getRealPath("/upload/community");
        File uploadDir = new File(uploadPath);

        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        String[] filenames = new String[3];
        int fileIndex = 0;

        for (Part part : request.getParts()) {

            if (!"upload".equals(part.getName())) {
                continue;
            }

            if (part.getSize() == 0) {
                continue;
            }

            if (fileIndex >= 3) {
                break;
            }

            String contentType = part.getContentType();

            if (!"image/jpeg".equals(contentType) && !"image/png".equals(contentType)) {
                throw new Exception("jpg, jpeg, png 파일만 업로드할 수 있습니다.");
            }

            if (part.getSize() > 5 * 1024 * 1024) {
                throw new Exception("이미지 1개당 최대 5MB까지 업로드할 수 있습니다.");
            }

            String originalName = part.getSubmittedFileName();
            String ext = "";

            if (originalName != null && originalName.lastIndexOf(".") != -1) {
                ext = originalName.substring(originalName.lastIndexOf("."));
            }

            String saveName = UUID.randomUUID().toString() + ext;

            part.write(uploadPath + File.separator + saveName);

            filenames[fileIndex] = saveName;
            fileIndex++;
        }

        CommunityVO board = new CommunityVO();
        board.setUser_num(user_num);
        board.setCategory(Integer.parseInt(request.getParameter("category")));
        board.setTitle(request.getParameter("title"));
        board.setContent(request.getParameter("content"));

        board.setImage1(filenames[0]);
        board.setImage2(filenames[1]);
        board.setImage3(filenames[2]);

        CommunityDAO dao = CommunityDAO.getInstance();
      
        dao.insertBoard(board);
        
        session.setAttribute("resultMsg", "글이 등록되었습니다.");
        return "redirect:/com/community/list.do";

        
    }
}