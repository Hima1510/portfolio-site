(function () {
  'use strict';

  var year = document.getElementById('year');
  if (year) year.textContent = String(new Date().getFullYear());

  var release = document.getElementById('release');
  if (release && window.fetch) {
    fetch('version.json', { cache: 'no-store' })
      .then(function (response) {
        return response.ok ? response.json() : Promise.reject(new Error('No version data'));
      })
      .then(function (version) {
        var sha = version.git_sha && version.git_sha !== 'unknown'
          ? ' (' + String(version.git_sha).slice(0, 7) + ')'
          : '';
        release.textContent = version.version + sha;
      })
      .catch(function () {
        release.textContent = 'Personal portfolio';
      });
  }
})();
