import { supabase } from '../../supabase.js?v=a77a873f';
import { trackVisit } from './analytics-track.js';
trackVisit();

    function isPDF(url) { return url && url.toLowerCase().includes('.pdf'); }

    const lightbox = document.getElementById('lightbox');
    let lightboxOpener = null;

    function openLightbox(thumbnailUrl, originalUrl) {
      const isFilePDF = isPDF(originalUrl);
      document.getElementById('lightboxImg').src = thumbnailUrl;
      const pdfLabel = document.getElementById('lightboxPdfLabel');
      const pdfLink  = document.getElementById('lightboxPdfLink');
      if (isFilePDF && originalUrl) {
        pdfLabel.style.display = 'block';
        pdfLink.href = originalUrl;
      } else {
        pdfLabel.style.display = 'none';
      }
      lightbox.classList.add('open');
      // Keep focus and scrolling inside the preview while it is open.
      lightboxOpener = document.activeElement;
      setBackground(true);
      document.getElementById('lightboxClose').focus();
    }

    function closeLightbox() {
      if (!lightbox.classList.contains('open')) return;
      lightbox.classList.remove('open');
      setBackground(false);
      lightboxOpener?.focus({ preventScroll: true });
    }

    function setBackground(locked) {
      ['main-content', 'cb-root', 'menuToggle'].forEach(id => {
        const el = document.getElementById(id);
        if (el) el.inert = locked;
      });
      document.body.style.overflow = locked ? 'hidden' : '';
      const lenis = window.Motion?.lenis?.();
      if (lenis) locked ? lenis.stop() : lenis.start();
    }

    async function loadCertifications() {
      const grid = document.getElementById('certGrid');
      const { data, error } = await supabase
        .from('certifications')
        .select('*')
        .order('sort_order');

      if (error || !data || data.length === 0) {
        grid.innerHTML = `<div class="state-box" style="grid-column:1/-1"><i class="fas fa-triangle-exclamation"></i><p>Couldn't load the certificates. Please refresh the page.</p></div>`;
        return;
      }

      document.getElementById('statTotal').textContent  = data.length;
      document.getElementById('statIssuer').textContent = new Set(data.map(c => c.issuer)).size;

      let delay = 0.3;
      grid.innerHTML = data.map(c => {
        const displayImg  = c.thumbnail_url || (c.image_url && !isPDF(c.image_url) ? c.image_url : null);
        const originalUrl = c.image_url;
        const isFilePDF   = isPDF(originalUrl);

        const previewArea = displayImg
          ? `<div class="cert-img-wrap" role="button" tabindex="0"
               aria-label="View certificate: ${c.cert_name}"
               data-thumbnail="${displayImg}"
               data-original="${originalUrl || ''}"
               data-is-pdf="${isFilePDF}">
               <img src="${displayImg}" alt="${c.cert_name}" loading="lazy">
               ${isFilePDF ? `<span class="pdf-badge"><i class="fas fa-file-pdf"></i> PDF</span>` : ''}
               <div class="cert-zoom-overlay ${isFilePDF ? 'pdf-overlay' : ''}">
                 <i class="fas fa-magnifying-glass-plus"></i>
                 <span>${isFilePDF ? 'View Preview' : 'View Certificate'}</span>
               </div>
             </div>`
          : `<div class="cert-img-wrap" style="cursor:default">
               <div class="cert-img-placeholder">
                 <div class="cert-frame"><i class="fas fa-certificate"></i></div>
                 <span class="cert-placeholder-label">No file yet</span>
               </div>
             </div>`;

        const d = delay; delay += 0.1;
        return `
          <section class="cert-row" style="animation:fadeUp .55s ease ${d}s forwards">
            ${previewArea}
            <div class="cert-body">
              <span class="cert-issuer">${c.issuer}</span>
              <p class="cert-name">${c.cert_name}</p>
              <div class="cert-footer">
                <span class="cert-date">${c.issued_date || '—'}</span>
                ${c.cert_url ? `<a href="${c.cert_url}" target="_blank" class="cert-link">Verify <i class="fas fa-arrow-right"></i></a>` : ''}
              </div>
            </div>
          </section>`;
      }).join('');

      document.querySelectorAll('.cert-img-wrap[data-thumbnail]').forEach(wrap => {
        const open = () => openLightbox(wrap.dataset.thumbnail, wrap.dataset.original);
        wrap.addEventListener('click', () => { wrap.focus({ preventScroll: true }); open(); });
        wrap.addEventListener('keydown', e => {
          if (e.key !== 'Enter' && e.key !== ' ') return;
          e.preventDefault();
          open();
        });
      });
    }

    document.getElementById('lightboxClose').addEventListener('click', closeLightbox);
    lightbox.addEventListener('click', e => {
      if (e.target === lightbox) closeLightbox();
    });
    document.addEventListener('keydown', e => {
      if (e.key === 'Escape') closeLightbox();
    });

    loadCertifications();
