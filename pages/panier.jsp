<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Set" %>
<%@ page import="chauss.Shoe" %>
<%@ page import="chauss.ShoeData" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Panier</title>
    <link rel="stylesheet" href="/Chaussures/css/panier.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>Votre panier</h1>
            <a class="continue-shopping" href="/Chaussures/shoes">Continuer vos achats</a>
        </header>
    <%
      @SuppressWarnings("unchecked")
      Map<Integer,Integer> cart = (Map<Integer,Integer>) session.getAttribute("cart");
      if(cart == null || cart.isEmpty()){ %>
        <div class="no-results"><p>Votre panier est vide.</p></div>
      <% } else {
          double subtotal = 0.0;
          int totalItems = 0;
          java.util.Map<Integer, Double> lineAmount = new java.util.HashMap<>();

          // first pass: compute line amounts and model quantities
          java.util.Map<String, Integer> modelQty = new java.util.HashMap<>();
          for(Integer id : cart.keySet()){
              Shoe s = ShoeData.getShoeById(id);
              if(s==null) continue;
              int qty = cart.get(id);
              double amt = s.getPrice() * qty;
              lineAmount.put(id, amt);
              subtotal += amt;
              totalItems += qty;
              String model = s.getName();
              modelQty.put(model, modelQty.getOrDefault(model, 0) + qty);
          }

          // compute after-model discounts per line
          java.util.Map<Integer, Double> afterModelLine = new java.util.HashMap<>();
          double afterModelTotal = 0.0;
          for(Integer id : lineAmount.keySet()){
              double amt = lineAmount.get(id);
              Shoe s = ShoeData.getShoeById(id);
              if(s != null){
                  String model = s.getName();
                  if(modelQty.get(model) >= 2){ amt = amt * 0.90; } // 10% off for model qty >=2
              }
              afterModelLine.put(id, amt);
              afterModelTotal += amt;
          }

          int distinctModels = modelQty.size();
          double bulkDiscount = (totalItems >= 5 && distinctModels >= 5) ? (afterModelTotal * 0.20) : 0.0;

          double totalWithRemise = afterModelTotal - bulkDiscount;
          double modelTotalDiscount = subtotal - afterModelTotal;
%>
<div class="cart-layout">
   <div class="cart-items">
       <%
       for(Integer id : cart.keySet()){
           Shoe s = ShoeData.getShoeById(id);
           if(s==null) continue;
           int qty = cart.get(id);
           double amtBefore = lineAmount.get(id);
           double amtAfterModel = afterModelLine.get(id);
           double bulkShare = (afterModelTotal>0) ? (amtAfterModel / afterModelTotal) * bulkDiscount : 0.0;
           double amtAfterAll = amtAfterModel - bulkShare;
       %>
       <div class="cart-item">
           <div class="item-info">
               <h3><%= s.getName() %></h3>
               <p><%= s.getBrand() %> - <%= s.getType() %></p>
               <p>Prix: <%= String.format("%.2f €", s.getPrice()) %></p>
           </div>
           <div class="item-controls">
               <div class="quantity-controls">
                   <button onclick="updateQty(<%= id %>, <%= qty %> - 1)">-</button>
                   <span id="qty-<%= id %>"><%= qty %></span>
                   <button onclick="updateQty(<%= id %>, <%= qty %> + 1)">+</button>
               </div>
               <p class="item-total"><%= String.format("%.2f €", amtAfterAll) %></p>
               <button onclick="removeItem(<%= id %>)">Retirer</button>
           </div>
       </div>
       <%
       }
       %>
   </div>
   <div class="cart-summary">
       <div class="summary">
           <h2>Résumé de la commande</h2>
           <div class="summary-line"><span>Sous-total:</span><span><%= String.format("%.2f €", subtotal) %></span></div>
           <div class="summary-line discount"><span>Remise par modèle:</span><span>-<%= String.format("%.2f €", modelTotalDiscount) %></span></div>
           <div class="summary-line discount"><span>Remise bulk:</span><span>-<%= String.format("%.2f €", bulkDiscount) %></span></div>
           <div class="summary-line total"><span>Total:</span><span><%= String.format("%.2f €", totalWithRemise) %></span></div>
           <button class="order-btn">Commander</button>
           <form action="/Chaussures/cart" method="post" style="display:inline;margin-top:10px;">
               <input type="hidden" name="action" value="clear">
               <button type="submit" class="clear-btn">Vider le panier</button>
           </form>
       </div>
   </div>
</div>
<% } %>
  </div>
  <script>
      function updateQty(id, newQty){
          if(newQty < 1) return;
          fetch('/Chaussures/cart', {
              method: 'POST',
              headers: {'Content-Type': 'application/x-www-form-urlencoded'},
              body: 'action=update&id=' + id + '&qty=' + newQty
          }).then(response => {
              if(response.ok){
                  location.reload();
              }
          });
      }
      function removeItem(id){
          fetch('/Chaussures/cart', {
              method: 'POST',
              headers: {'Content-Type': 'application/x-www-form-urlencoded'},
              body: 'action=remove&id=' + id
          }).then(() => location.reload());
      }
  </script>
</body>
</html>
