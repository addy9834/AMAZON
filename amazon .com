/*
Custom E-commerce React Template
Type: code/react (single-file React component + inline components)
Author: ChatGPT (GPT-5 Thinking mini)

WHAT THIS FILE IS:
- A single-file React app (App.jsx) that provides a complete client-side e-commerce template.
- It is *inspired* by large marketplaces but intentionally uses an original layout, fonts, colors, and components.
- Includes: Header (search + categories), Product Grid, Product Card, Product Detail modal, Cart drawer, Checkout mock, sample product data, and theme settings.

HOW TO USE:
1) Create a new React app (Vite or Create React App) and add Tailwind CSS.
   Example with Vite + React + Tailwind:
     npm create vite@latest my-shop -- --template react
     cd my-shop
     npm install
     Install Tailwind (follow Tailwind docs for Create React App or Vite)
2) Replace src/App.jsx with the contents of this file. Also ensure tailwind is set up and index.css imports Tailwind base/styles.
3) Optional: Add Google Fonts in index.html (e.g., Inter & Montserrat). Example:
   <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&family=Montserrat:wght@400;600;700&display=swap" rel="stylesheet">
   Then in tailwind config, extend fontFamily.
4) Run: npm run dev (Vite) or npm start (CRA).

CUSTOMIZATION NOTES:
- Theme: adjust the `theme` object below (colors, primary, accent).
- Fonts & spacing: update Tailwind config and index.css.
- Replace sample product images with your own images or a product CDN.

LEGAL NOTE:
This template is intentionally an original design. Do not copy Amazon's exact logos, branding, or proprietary content.
*/

import React, { useState, useMemo } from 'react';

// Simple utility to format currency
const fmt = (n) => {
  return `₹${n.toLocaleString('en-IN')}`;
};

// Theme settings (easy to change)
const theme = {
  primary: 'bg-gradient-to-r from-emerald-500 to-emerald-600',
  button: 'bg-emerald-600 hover:bg-emerald-700 text-white',
  card: 'shadow-lg rounded-2xl',
  accent: 'text-emerald-600',
};

// Sample product data
const SAMPLE_PRODUCTS = [
  {
    id: 'p1',
    title: 'UltraComfort Wireless Headphones',
    price: 2499,
    rating: 4.5,
    reviews: 3421,
    image: 'https://images.unsplash.com/photo-1518444022895-8d1f27a1d4b3?q=80&w=800&auto=format&fit=crop&crop=entropy',
    prime: true,
    description: 'Premium wireless headphones with active noise cancellation, 30h battery, and fast charge.',
    category: 'Electronics',
  },
  {
    id: 'p2',
    title: 'Everyday Running Shoes - Lightweight',
    price: 1999,
    rating: 4.2,
    reviews: 1284,
    image: 'https://images.unsplash.com/photo-1528701800484-9b5a6d5b2d02?q=80&w=800&auto=format&fit=crop&crop=entropy',
    prime: false,
    description: 'Breathable running shoes with cushioned sole for daily runs and gym sessions.',
    category: 'Footwear',
  },
  {
    id: 'p3',
    title: 'Compact Air Fryer 4L',
    price: 3499,
    rating: 4.6,
    reviews: 902,
    image: 'https://images.unsplash.com/photo-1600891964599-f61ba0e24092?q=80&w=800&auto=format&fit=crop&crop=entropy',
    prime: true,
    description: '4-litre air fryer for healthy, quick meals with digital controls and presets.',
    category: 'Home Appliances',
  },
  {
    id: 'p4',
    title: 'Classic Leather Wallet - Minimal',
    price: 899,
    rating: 4.1,
    reviews: 431,
    image: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?q=80&w=800&auto=format&fit=crop&crop=entropy',
    prime: false,
    description: 'Slim leather wallet with RFID protection and multiple card slots.',
    category: 'Accessories',
  },
  // add more sample items as needed
];

// Header component
function Header({ onToggleCart, cartCount, onSearch, categories, onSelectCategory }) {
  const [q, setQ] = useState('');

  const handleSearch = (e) => {
    e.preventDefault();
    onSearch(q.trim());
  };

  return (
    <header className={`sticky top-0 z-40 ${theme.card} bg-white/90 backdrop-blur-md`}>
      <div className="max-w-7xl mx-auto px-4 py-3 flex items-center gap-4">
        <div className="flex items-center gap-3">
          <div className={`p-2 rounded-lg ${theme.primary} text-white font-bold text-lg`}>Shoply</div>
          <nav className="hidden md:flex gap-3 text-sm text-gray-600">
            {['All','Electronics','Footwear','Home Appliances','Accessories'].map((cat) => (
              <button key={cat} onClick={() => onSelectCategory(cat)} className="px-2 py-1 rounded hover:bg-gray-100">{cat}</button>
            ))}
          </nav>
        </div>

        <form onSubmit={handleSearch} className="flex-1">
          <div className="flex gap-2 items-center">
            <input value={q} onChange={(e) => setQ(e.target.value)} className="w-full rounded-full border px-4 py-2 focus:outline-none focus:ring-2 focus:ring-emerald-300" placeholder="Search for products, brands and more" />
            <button type="submit" className={`px-4 py-2 rounded-full ${theme.button}`}>Search</button>
          </div>
        </form>

        <div className="flex items-center gap-3">
          <button className="text-sm hidden sm:block">Hello, Guest<br/><span className="font-semibold">Sign In</span></button>
          <button onClick={onToggleCart} className="relative p-2 rounded-lg hover:bg-gray-100">
            <svg xmlns="http://www.w3.org/2000/svg" className="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13l-2 7m5-7v7m6-7v7" /></svg>
            {cartCount>0 && <span className="absolute -top-1 -right-1 bg-red-500 text-white text-xs rounded-full px-1">{cartCount}</span>}
          </button>
        </div>
      </div>
    </header>
  );
}

// ProductCard component
function ProductCard({ p, onOpen }) {
  return (
    <div className={`p-4 bg-white ${theme.card} overflow-hidden`}>
      <div className="relative">
        <img src={p.image} alt={p.title} className="w-full h-44 object-cover rounded-lg" />
        {p.prime && <div className="absolute top-2 left-2 bg-white/90 text-xs px-2 py-1 rounded">FastShip</div>}
      </div>
      <h3 className="mt-3 font-semibold text-sm line-clamp-2">{p.title}</h3>
      <div className="mt-2 flex items-center justify-between">
        <div>
          <div className="text-lg font-bold">{fmt(p.price)}</div>
          <div className="text-xs text-gray-500">{p.rating} ⭐ ({p.reviews})</div>
        </div>
        <button onClick={() => onOpen(p)} className={`px-3 py-1 rounded ${theme.button} text-sm`}>View</button>
      </div>
    </div>
  );
}

// ProductDetail modal
function ProductModal({ product, onClose, onAdd }) {
  if (!product) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40">
      <div className="bg-white rounded-2xl max-w-4xl w-full p-6 shadow-2xl">
        <div className="flex gap-6">
          <img src={product.image} alt={product.title} className="w-1/3 h-60 object-cover rounded-lg" />
          <div className="flex-1">
            <h2 className="text-2xl font-bold">{product.title}</h2>
            <p className="text-sm text-gray-500 mt-2">{product.description}</p>
            <div className="mt-4 flex items-center gap-4">
              <div className="text-2xl font-bold">{fmt(product.price)}</div>
              <div className="text-sm text-gray-500">{product.rating} ⭐ • {product.reviews} reviews</div>
            </div>

            <div className="mt-6 flex gap-3">
              <button onClick={() => onAdd(product)} className={`px-5 py-2 rounded ${theme.button}`}>Add to Cart</button>
              <button onClick={onClose} className="px-5 py-2 rounded border">Close</button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

// Cart Drawer
function CartDrawer({ open, onClose, items, onChangeQty, onRemove, onCheckout }) {
  const total = items.reduce((s, it) => s + it.price * it.qty, 0);
  return (
    <div className={`fixed top-0 right-0 h-full z-50 transition-transform ${open ? 'translate-x-0' : 'translate-x-full'}`}>
      <div className="w-[380px] h-full bg-white shadow-2xl p-6 flex flex-col">
        <div className="flex items-center justify-between">
          <h3 className="text-lg font-bold">Your Cart</h3>
          <button onClick={onClose} className="text-gray-500">Close</button>
        </div>
        <div className="mt-4 flex-1 overflow-auto">
          {items.length===0 && <div className="text-gray-500">Cart is empty</div>}
          <div className="space-y-4 mt-2">
            {items.map((it) => (
              <div key={it.id} className="flex items-center gap-3">
                <img src={it.image} alt={it.title} className="w-16 h-16 object-cover rounded" />
                <div className="flex-1">
                  <div className="font-semibold text-sm">{it.title}</div>
                  <div className="text-xs text-gray-500">{fmt(it.price)}</div>
                  <div className="mt-2 flex items-center gap-2">
                    <button onClick={() => onChangeQty(it.id, it.qty-1)} className="px-2 py-1 border rounded">-</button>
                    <div className="px-2">{it.qty}</div>
                    <button onClick={() => onChangeQty(it.id, it.qty+1)} className="px-2 py-1 border rounded">+</button>
                    <button onClick={() => onRemove(it.id)} className="ml-2 text-sm text-red-500">Remove</button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
        <div className="mt-4">
          <div className="flex items-center justify-between text-sm text-gray-600">Subtotal <div className="font-bold">{fmt(total)}</div></div>
          <div className="mt-4 flex gap-2">
            <button onClick={onCheckout} disabled={items.length===0} className={`flex-1 px-4 py-2 rounded ${theme.button} ${items.length===0 ? 'opacity-50 cursor-not-allowed' : ''}`}>Proceed to Checkout</button>
            <button onClick={onClose} className="px-4 py-2 rounded border">Continue Shopping</button>
          </div>
        </div>
      </div>
    </div>
  );
}

// Main App
export default function App() {
  const [products] = useState(SAMPLE_PRODUCTS);
  const [query, setQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('All');
  const [cartOpen, setCartOpen] = useState(false);
  const [cart, setCart] = useState([]);
  const [activeProduct, setActiveProduct] = useState(null);

  const filtered = useMemo(() => {
    const q = query.toLowerCase();
    return products.filter((p) => {
      if (selectedCategory !== 'All' && p.category !== selectedCategory) return false;
      if (!q) return true;
      return p.title.toLowerCase().includes(q) || p.description.toLowerCase().includes(q);
    });
  }, [products, query, selectedCategory]);

  const handleAdd = (p) => {
    setCart((prev) => {
      const exists = prev.find((x) => x.id === p.id);
      if (exists) return prev.map((x) => x.id === p.id ? { ...x, qty: x.qty + 1 } : x);
      return [...prev, { ...p, qty: 1 }];
    });
    setCartOpen(true);
  };

  const handleChangeQty = (id, qty) => {
    if (qty <= 0) {
      setCart((c) => c.filter((x) => x.id !== id));
    } else {
      setCart((c) => c.map((x) => x.id === id ? { ...x, qty } : x));
    }
  };

  const handleRemove = (id) => setCart((c) => c.filter((x) => x.id !== id));

  const handleCheckout = () => {
    // Simple mock: clear cart and show success
    alert('Checkout mock: order placed! (This is a demo)');
    setCart([]);
    setCartOpen(false);
  };

  return (
    <div className="min-h-screen bg-gray-50 font-sans">
      <Header onToggleCart={() => setCartOpen((s) => !s)} cartCount={cart.reduce((s, it) => s + it.qty, 0)} onSearch={(q)=>setQuery(q)} categories={[]} onSelectCategory={(c)=>{setSelectedCategory(c); setQuery('');}} />

      <main className="max-w-7xl mx-auto px-4 py-8">
        <section className="grid grid-cols-1 md:grid-cols-4 gap-6">
          <aside className="hidden md:block">
            <div className="bg-white p-4 rounded-2xl shadow-md">
              <h4 className="font-semibold mb-3">Filters</h4>
              <div className="space-y-2 text-sm">
                <div>Category</div>
                {['All','Electronics','Footwear','Home Appliances','Accessories'].map((c) => (
                  <button key={c} onClick={() => setSelectedCategory(c)} className={`w-full text-left px-3 py-2 rounded ${selectedCategory===c ? 'bg-emerald-50' : ''}`}>{c}</button>
                ))}
              </div>
            </div>
          </aside>

          <div className="md:col-span-3">
            <div className="mb-4 flex items-center justify-between">
              <h1 className="text-2xl font-bold">Top picks for you</h1>
              <div className="text-sm text-gray-500">Showing {filtered.length} products</div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
              {filtered.map((p) => (
                <ProductCard key={p.id} p={p} onOpen={(prod)=>setActiveProduct(prod)} />
              ))}
            </div>

            <div className="mt-8 bg-white p-6 rounded-2xl shadow-md">
              <h3 className="font-bold">Why Shoply?</h3>
              <p className="text-sm text-gray-600 mt-2">Fast delivery, easy returns, and curated products. This sample template is customizable: change colors, fonts, images and integrate with your backend or payment gateway.</p>
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t py-6 mt-8 bg-white">
        <div className="max-w-7xl mx-auto px-4 text-sm text-gray-500">© {new Date().getFullYear()} Shoply — A demo e‑commerce template. Customize as needed.</div>
      </footer>

      <ProductModal product={activeProduct} onClose={()=>setActiveProduct(null)} onAdd={(p)=>{handleAdd(p); setActiveProduct(null);}} />

      <CartDrawer open={cartOpen} onClose={()=>setCartOpen(false)} items={cart} onChangeQty={handleChangeQty} onRemove={handleRemove} onCheckout={handleCheckout} />
    </div>
  );
}
