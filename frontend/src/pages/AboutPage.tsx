import { useAbout } from "../api/hooks";
import type { Application } from "../api/types";
import { ErrorBox, Loading } from "../components/ui";

const ORIGINS: [Application["origin"], string, string][] = [
  ["gateway", "Gateway", "The applications of snmp2iec104 itself."],
  ["library", "Erlang libraries", "Third-party Erlang dependencies, built into the release."],
  ["otp", "Erlang/OTP", "Applications of the Erlang/OTP runtime that are loaded."],
];

export function AboutPage() {
  const about = useAbout();
  const ui = __UI_PACKAGES__;
  return (
    <div className="page">
      <h1>About</h1>
      <ErrorBox error={about.error} />
      {about.isPending ? <Loading /> : null}
      {about.data ? (
        <>
          <table className="narrow">
            <tbody>
              <tr>
                <th>snmp2iec104</th>
                <td className="mono">{about.data.version}</td>
              </tr>
              <tr>
                <th>Web UI</th>
                <td className="mono">{__UI_VERSION__}</td>
              </tr>
              <tr>
                <th>Erlang/OTP</th>
                <td className="mono">
                  {about.data.otp_release} <span className="muted">(ERTS {about.data.erts_version})</span>
                </td>
              </tr>
              <tr>
                <th>System</th>
                <td className="mono">{about.data.system}</td>
              </tr>
            </tbody>
          </table>
          {ORIGINS.map(([origin, title, hint]) => {
            const apps = about.data.applications.filter((a) => a.origin === origin);
            return apps.length > 0 ? (
              <section key={origin}>
                <h2>{title}</h2>
                <p className="muted">{hint}</p>
                <table className="compact">
                  <thead>
                    <tr>
                      <th>Application</th>
                      <th>Version</th>
                      <th>Description</th>
                    </tr>
                  </thead>
                  <tbody>
                    {apps.map((a) => (
                      <tr key={a.name}>
                        <td className="mono">
                          {a.name}
                          {a.running ? null : <span className="muted"> (loaded)</span>}
                        </td>
                        <td className="mono">{a.version}</td>
                        <td>{a.description}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </section>
            ) : null;
          })}
        </>
      ) : null}
      {(["runtime", "build"] as const).map((kind) => (
        <section key={kind}>
          <h2>{kind === "runtime" ? "Web UI packages" : "Web UI build tools"}</h2>
          <p className="muted">
            {kind === "runtime"
              ? "npm packages bundled into the web UI."
              : "npm packages used to build and test the web UI; not part of the bundle."}
          </p>
          <table className="compact">
            <thead>
              <tr>
                <th>Package</th>
                <th>Version</th>
                <th>License</th>
              </tr>
            </thead>
            <tbody>
              {ui
                .filter((p) => p.kind === kind)
                .map((p) => (
                  <tr key={p.name}>
                    <td className="mono">{p.name}</td>
                    <td className="mono">{p.version}</td>
                    <td>{p.license}</td>
                  </tr>
                ))}
            </tbody>
          </table>
        </section>
      ))}
    </div>
  );
}
