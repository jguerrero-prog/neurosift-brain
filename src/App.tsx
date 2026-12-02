import { useEffect, useState } from "react";
import { AppBar, StatusBar } from "@ui";
import { applyTheme, THEME_OPTIONS, useThemeChoice } from "./theme";
import { fetchLastUpdated } from "./data/fetchData";
import { Credits } from "./Credits";
import { useRoute } from "./route";
import { Workspace } from "./Workspace";
import { neurosiftHome } from "./neurosift";
import { Wordmark } from "./shared/brand/Wordmark";
import foldMarkSm from "./assets/logo/fold-mark-sm.svg";
import "./App.css";

const BASE = import.meta.env.BASE_URL;

const formatUpdated = (timestamp: string) =>
  new Date(timestamp).toLocaleDateString(undefined, {
    month: "short",
    day: "numeric",
    year: "numeric",
  });

/** The shell every page shares: Neurosift's app bar, the page, and the status bar with credits. */
export function App() {
  const route = useRoute();
  const theme = useThemeChoice();
  const [updated, setUpdated] = useState<string>();

  useEffect(() => {
    fetchLastUpdated()
      .then((data) => setUpdated(formatUpdated(data.timestamp)))
      .catch(() => setUpdated(undefined));
  }, []);

  const displayMenu = [
    {
      label: "Theme",
      items: THEME_OPTIONS.map(({ value, label }) => ({
        label,
        checked: theme === value,
        onSelect: () => applyTheme(value),
      })),
    },
  ];

  return (
    <div className="atlas-app">
      <AppBar
        homeHref={BASE}
        logo={<img src={foldMarkSm} alt="" className="atlas-app-mark" />}
        wordmark={
          <span className="atlas-wordmark">
            <Wordmark size="sm" />
            <span className="atlas-wordmark-product">Brain</span>
          </span>
        }
        name="Neurosift Brain"
        byline={
          <>
            {/* Spaces kept for the link's name; the byline's gap spaces them on screen. */}
            {"on "}
            <img
              src={`${BASE}dandi-atlas-mark.png`}
              alt=""
              className="atlas-byline-mark"
            />
            {" DANDI Atlas"}
          </>
        }
        actions={[
          {
            label: "Back to Neurosift",
            href: neurosiftHome,
            icon: "chevron--left",
            collapses: true,
          },
          {
            label: "Display",
            icon: "light",
            collapses: true,
            menu: displayMenu,
          },
          {
            label: "Original viewer",
            href: `${BASE}legacy/index.html`,
            icon: "launch",
            collapses: true,
          },
          {
            label: "View the code on GitHub",
            href: "https://github.com/jguerrero-prog/neurosift-brain",
            icon: "logo--github",
            iconOnly: true,
            external: true,
          },
        ]}
      />
      <Workspace route={route} />
      <StatusBar
        version="Neurosift Brain"
        items={updated ? [`Data updated ${updated}`] : []}
        details={<Credits />}
      />
    </div>
  );
}
