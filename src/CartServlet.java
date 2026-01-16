import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Map;
import java.util.HashMap;
import chauss.Shoe;
import chauss.ShoeData;

public class CartServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // forward to panier.jsp for viewing
        req.getRequestDispatcher("/pages/panier.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action") != null ? req.getParameter("action") : "add";
        HttpSession session = req.getSession(true);
        @SuppressWarnings("unchecked")
        Map<Integer,Integer> cart = (Map<Integer,Integer>) session.getAttribute("cart");
        if (cart == null) { cart = new HashMap<>(); session.setAttribute("cart", cart); }

        if("add".equalsIgnoreCase(action)){
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                Shoe s = ShoeData.getShoeById(id);
                if(s != null){
                    int currentStock = s.getStock();
                    int qty = 1;
                    try { qty = Integer.parseInt(req.getParameter("qty")); } catch(Exception e) { qty = 1; }
                    qty = Math.max(1, qty);
                    int currentCartQty = cart.getOrDefault(id, 0);
                    if(currentStock >= qty){
                        cart.put(id, currentCartQty + qty);
                        ShoeData.updateStock(id, currentStock - qty);
                    }
                }
            } catch(Exception ignored) {}
        } else if("remove".equalsIgnoreCase(action)){
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                int currentCartQty = cart.getOrDefault(id, 0);
                if(currentCartQty > 0){
                    Shoe s = ShoeData.getShoeById(id);
                    if(s != null){
                        int currentStock = s.getStock();
                        ShoeData.updateStock(id, currentStock + currentCartQty);
                    }
                    cart.remove(id);
                }
            } catch(Exception ignored) {}
        } else if("update".equalsIgnoreCase(action)){
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                int newQty = Integer.parseInt(req.getParameter("qty"));
                int oldQty = cart.getOrDefault(id, 0);
                if(newQty > 0){
                    Shoe s = ShoeData.getShoeById(id);
                    if(s != null){
                        int currentStock = s.getStock();
                        int diff = newQty - oldQty;
                        if(currentStock >= diff){
                            cart.put(id, newQty);
                            ShoeData.updateStock(id, currentStock - diff);
                        }
                    }
                } else {
                    // remove
                    Shoe s = ShoeData.getShoeById(id);
                    if(s != null){
                        int currentStock = s.getStock();
                        ShoeData.updateStock(id, currentStock + oldQty);
                    }
                    cart.remove(id);
                }
            } catch(Exception ignored) {}
        } else if("clear".equalsIgnoreCase(action)){
            for(Map.Entry<Integer,Integer> entry : cart.entrySet()){
                int id = entry.getKey();
                int qty = entry.getValue();
                Shoe s = ShoeData.getShoeById(id);
                if(s != null){
                    int currentStock = s.getStock();
                    ShoeData.updateStock(id, currentStock + qty);
                }
            }
            cart.clear();
        }

        // after mutation redirect to cart view
        resp.sendRedirect(req.getContextPath() + "/cart");
    }
}
